# AWS Glue Cost Analyzer 💰

A comprehensive toolkit for analyzing AWS Glue job costs, utilization, and optimization opportunities. This production-safe solution provides job-wise cost breakdown, verification against AWS Cost Explorer, and intelligent recommendations for resource optimization.

## 🌟 Features

### 1. **Job-wise Cost Analysis** (`glue_job_costing.sh`)
- ✅ Production-safe (read-only operations)
- 📊 Fetches actual AWS Glue costs from Cost Explorer
- 🔍 Analyzes all Glue jobs in your AWS account
- 💵 Proportional cost allocation based on DPU-hours
- 🎯 Identifies duplicate/copied jobs
- 📈 Detects high-cost and low-utilization jobs
- ✔️ Verifies cost reconciliation with billing data
- 📑 Generates detailed Excel reports with two sheets:
  - Job Cost Breakdown
  - Verification Summary

### 2. **Python Shell DPU Optimization** (`glue_python_shell_dpu_verification.sh`)
- 🔬 Deep analysis of Python Shell jobs
- 📉 CloudWatch metrics integration (CPU, Memory)
- ⏱️ Runtime variance analysis
- 🎯 Smart DPU recommendations (INCREASE/REDUCE/KEEP)
- 📊 Generates actionable Excel report

## 📋 Prerequisites

### AWS CLI
```bash
# Install AWS CLI
# Windows (PowerShell)
msiexec.exe /i https://awscli.amazonaws.com/AWSCLIV2.msi

# Linux/macOS
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install

# Configure AWS credentials
aws configure
```

### Python Dependencies
```bash
pip install boto3 pandas openpyxl numpy
```

### AWS IAM Permissions Required

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "ce:GetCostAndUsage",
        "glue:GetJobs",
        "glue:GetJobRuns",
        "cloudwatch:GetMetricStatistics",
        "logs:DescribeLogStreams"
      ],
      "Resource": "*"
    }
  ]
}
```

## 🚀 Usage

### Step 1: Generate Job Cost Report

```bash
chmod +x glue_job_costing.sh
./glue_job_costing.sh
```

**Output:** `aws_glue_job_cost_report.xlsx`

This report includes:
- Job Name
- Job Type (ETL/PythonShell)
- Worker Type and Count
- Runtime statistics (last 30 days)
- Total DPU Hours
- Estimated Cost (USD)
- % of Total Glue Cost
- Optimization Remarks

### Step 2: (Optional) Verify Python Shell Jobs

```bash
chmod +x glue_python_shell_dpu_verification.sh
./glue_python_shell_dpu_verification.sh
```

**Input:** `aws_glue_job_cost_report.xlsx` (from Step 1)  
**Output:** `aws_glue_python_shell_dpu_verification.xlsx`

This report provides:
- Current DPU allocation
- Average runtime and variance
- CPU and Memory utilization
- DPU recommendations with reasoning

## 📊 Sample Output

### Job Cost Breakdown Sheet
| Job Name | Job Type | Worker Type | Estimated Cost | % of Total | Optimization Remarks |
|----------|----------|-------------|----------------|------------|---------------------|
| etl-prod-pipeline | ETL | G.2X | $234.56 | 45.2% | Configuration appears optimized |
| data-cleanup-copy | ETL | G.1X | $123.45 | 23.8% | Duplicate/copied job detected |
| legacy-processor | PythonShell | - | $89.12 | 17.2% | Low utilization – candidate for consolidation |

### Verification Summary Sheet
| Check | Value |
|-------|-------|
| Total AWS Glue Cost (Cost Explorer) | $519.24 |
| Sum of Job-wise Costs | $519.24 |
| Difference | $0.00 |
| Reconciliation Status | ✅ VERIFIED |

## 🎯 Optimization Insights

The scripts automatically flag:

1. **Duplicate Jobs** - Jobs with similar names (copy, test variants)
2. **High-Cost Jobs** - Jobs consuming >10% of total Glue budget
3. **Low Utilization** - Jobs with ≤2 runs in 30 days
4. **Python Shell Jobs** - Requiring DPU verification
5. **DPU Sizing Issues** - Over/under-provisioned resources

## ⚙️ Configuration

You can modify these variables at the top of `glue_job_costing.sh`:

```bash
REGION="ap-south-1"        # AWS region
OUTPUT="aws_glue_job_cost_report.xlsx"
DAYS=30                     # Analysis window
```

## 🔒 Security & Production Safety

- ✅ **Read-only operations** - No modifications to AWS resources
- ✅ **No job execution** - Analysis only
- ✅ **No state changes** - Safe to run in production
- ✅ **Error handling** with `set -euo pipefail`

## 🛠️ Troubleshooting

### Issue: "Unable to fetch AWS Glue cost from Cost Explorer"
**Solution:** Ensure you have `ce:GetCostAndUsage` permission and AWS CLI is configured for `us-east-1` (Cost Explorer requires this region)

### Issue: Empty metrics in DPU verification report
**Solution:** CloudWatch metrics may not be available for all jobs. The script gracefully handles missing data with `None` values.

### Issue: "ModuleNotFoundError: No module named 'openpyxl'"
**Solution:** 
```bash
pip install openpyxl
```

## 📈 Best Practices

1. **Run monthly** to track cost trends
2. **Compare reports** across months to measure optimization impact
3. **Act on recommendations** - consolidate duplicates, right-size DPUs
4. **Monitor high-cost jobs** more frequently
5. **Archive reports** for audit and compliance

## 🤝 Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

## 📄 License

MIT License - feel free to use and modify for your organization's needs.

## 📞 Support

For issues or questions:
- Open a GitHub issue
- Check AWS Glue documentation
- Review CloudWatch metrics for additional insights

## 🔗 Related Resources

- [AWS Glue Pricing](https://aws.amazon.com/glue/pricing/)
- [AWS Cost Explorer Documentation](https://docs.aws.amazon.com/cost-management/latest/userguide/ce-what-is.html)
- [AWS Glue Best Practices](https://docs.aws.amazon.com/glue/latest/dg/best-practices.html)

---

**Made with ❤️ for AWS cost optimization**
