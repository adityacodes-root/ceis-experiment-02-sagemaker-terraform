Terraform configuration for creating a SageMaker execution role and notebook instance for developing and running Python workflows in JupyterLab as part of the Cloud-Enabled Intelligent Systems course.

## Requirements

- Terraform 1.5 or later
- AWS credentials configured locally
- AWS permissions to create IAM roles and policies and SageMaker notebook instances

Do not store AWS access keys in this project or commit them to source control.

## Provision

From this directory, run:

```powershell
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

The defaults use AWS region `ap-south-1`, instance type `ml.t3.medium`, and a 5 GiB notebook volume. Set Terraform variables to change these values.

After provisioning, use the `sagemaker_notebook_instance_url` output to open the notebook environment. Create a Python notebook and run the Experiment 2 sample code there. The execution role is also used to access permitted SageMaker and S3 resources.

SageMaker notebook instances incur charges while running. Stop the instance when not in use. Remove the resources after the practical with:

```powershell
terraform destroy
```
