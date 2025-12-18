#!/bin/bash
set -euo pipefail

INPUT_FILE="aws_glue_job_cost_report.xlsx"
OUTPUT_FILE="aws_glue_python_shell_dpu_verification.xlsx"
REGION="ap-south-1"
DAYS=30

python3 << PYEOF
import boto3
import pandas as pd
import numpy as np
from datetime import datetime, timedelta, timezone

# -----------------------------
# Load input sheet
# -----------------------------
df = pd.read_excel(
    "aws_glue_job_cost_report.xlsx",
    sheet_name="Job_Cost_Breakdown"
)

# Filter only Python shell jobs needing verification
df = df[df["Optimization Remarks"].str.contains(
    "Python shell job", na=False
)]

glue = boto3.client("glue", region_name="ap-south-1")
cw = boto3.client("cloudwatch", region_name="ap-south-1")
logs = boto3.client("logs", region_name="ap-south-1")

cutoff = datetime.now(timezone.utc) - timedelta(days=30)
results = []

# -----------------------------
# Helper: CloudWatch metric
# -----------------------------
def get_avg_metric(metric, job_name):
    resp = cw.get_metric_statistics(
        Namespace="AWS/Glue",
        MetricName=metric,
        Dimensions=[{"Name": "JobName", "Value": job_name}],
        StartTime=cutoff,
        EndTime=datetime.now(timezone.utc),
        Period=3600,
        Statistics=["Average"]
    )
    pts = resp.get("Datapoints", [])
    return round(np.mean([p["Average"] for p in pts]), 2) if pts else None

# -----------------------------
# Analyse each job
# -----------------------------
for _, row in df.iterrows():
    job = row["Job Name"]
    dpu = row["Max Capacity (DPU)"]

    runtimes = []

    paginator = glue.get_paginator("get_job_runs")
    for page in paginator.paginate(JobName=job):
        for r in page["JobRuns"]:
            if r.get("StartedOn") and r.get("CompletedOn"):
                if r["StartedOn"] >= cutoff:
                    mins = (r["CompletedOn"] - r["StartedOn"]).total_seconds() / 60
                    runtimes.append(mins)

    avg_runtime = round(np.mean(runtimes), 2) if runtimes else None
    variance = round(np.var(runtimes), 2) if runtimes else None

    cpu = get_avg_metric("CPUUtilization", job)
    mem = get_avg_metric("MemoryUtilization", job)

    # -----------------------------
    # Recommendation logic
    # -----------------------------
    if avg_runtime and avg_runtime < 3 and cpu and cpu < 30:
        rec = "REDUCE DPU"
        reason = "Low runtime and low CPU usage"
    elif cpu and cpu > 90:
        rec = "INCREASE DPU"
        reason = "CPU saturation observed"
    else:
        rec = "KEEP DPU"
        reason = "Runtime and CPU within acceptable range"

    results.append([
        job, dpu, avg_runtime, variance, cpu, mem, rec, reason
    ])

# -----------------------------
# Output Excel
# -----------------------------
out = pd.DataFrame(results, columns=[
    "Job Name",
    "Current DPU",
    "Avg Runtime (min)",
    "Runtime Variance",
    "Avg CPU %",
    "Avg Memory %",
    "DPU Recommendation",
    "Reason"
])

out.to_excel("aws_glue_python_shell_dpu_verification.xlsx", index=False)

print("Verification & recommendation report generated:",
      "aws_glue_python_shell_dpu_verification.xlsx")
PYEOF
