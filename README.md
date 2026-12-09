# Netflix — AWS DevOps CI/CD Pipeline

This project demonstrates a CI/CD workflow for deploying the Netflix React application to an EC2 instance using Docker and AWS Developer Tools.

* `GitHub`: For source code management

* `CodeBuild`: For building and testing our code in a serverless fashion

* `CodeDeploy`: To deploy our code

* `CodePipeline`: To streamline the CI/CD pipeline

* `System Manager`: To store Parameters

* `DockerHub`: To store Docker Images in a Repository

* `Identity and Access Management` (IAM) for creating a Service Role

* `S3` for artifact storing

* `EC2` for Deployment

Clone this Repository

```elixir
git clone https://github.com/muyiwadoes/netflix.git
```

# **Project Architecture**

![](https://miro.medium.com/v2/resize:fit:1431/1*9s2m5NLVfW-A3IbDRg3b1w.png)

# **Setting Up GitHub as the Source**

The application source code is maintained in the GitHub repository:

`https://github.com/muyiwadoes/netflix`

To connect GitHub to AWS CodePipeline:

1. Open AWS CodePipeline and create or edit your pipeline.
2. In the source stage, select **GitHub (via GitHub App)** as the source provider.
3. Create or select an AWS CodeStar connection and complete the GitHub authorization process.
4. Select the `muyiwadoes/netflix` repository.
5. Select the `main` branch.
6. Configure the source trigger to start the pipeline when changes are pushed to the selected branch.
7. Save the source stage and verify that the connection is available.

The GitHub connection is managed by AWS. Do not create or commit personal access tokens, SSH private keys, or other credentials in this repository.

# **Setting Up CodeBuild**

* Click on `Create build project`

* Follow this steps

![](https://miro.medium.com/v2/resize:fit:802/1*hF5pB28HSV3hK4BAnyyYpw.png)

![](https://miro.medium.com/v2/resize:fit:802/1*y3cQxzMHMprg4GSYFk_9Qg.png)

![](https://miro.medium.com/v2/resize:fit:802/1*y3cQxzMHMprg4GSYFk_9Qg.png)

* CodeBuild will need `buildspec.yaml` to build a project.

* The `buildspec.yaml` file is in the repository root folder.

* Also, This project will containerize so that select the `Enable this flag if you want to build Docker images or want your builds to get elevated privileges.`

![](https://miro.medium.com/v2/resize:fit:802/1*WUg10Pj1em5re2Dj0BLLQQ.png)

* In this project, we will build and push a Docker image to the DockerHub repository.

* So, We need DockerHub credentials like `Username` and `Password`.

* Also, we are using a free API to consume movie/TV data in this Project. [TMDB](https://www.themoviedb.org/).

# **Using** `AWS System Manager` for storing secrets

* Goto `AWS System Manager` dashboard.

* Click on `Parameter Store` -&gt; `Create parameter`

* In Parameter details

***Add*** `DockerHub Username`

*Name:* `/myapp/docker-credentials/username`

*Type:* `SecureString`

*Value: Add Your DockerHub Username*

***Add*** `DockerHub Password`

*Name:* `/myapp/docker-credentials/password`

*Type:* `SecureString`

*Value: Add Your DockerHub Password or secret token*

***Add*** `TMDB API Key`

*Name:* `/myapp/api/key`

*Type:* `SecureString`

*Value: Add Your TMDB API key*

* Add an inline policy to the CodeBuild service role so it can retrieve only the parameters required by this project.

* Replace `<AWS_REGION>` and `<AWS_ACCOUNT_ID>` with your actual AWS Region and 12-digit account ID.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "ssm:GetParameters",
      "Resource": [
        "arn:aws:ssm:<AWS_REGION>:<AWS_ACCOUNT_ID>:parameter/myapp/docker-credentials/username",
        "arn:aws:ssm:<AWS_REGION>:<AWS_ACCOUNT_ID>:parameter/myapp/docker-credentials/password",
        "arn:aws:ssm:<AWS_REGION>:<AWS_ACCOUNT_ID>:parameter/myapp/api/key"
      ]
    }
  ]
}
```

* If these SecureString parameters use a customer-managed KMS key, also grant `kms:Decrypt` on that specific KMS key. Do not grant unrestricted KMS access.

![](https://miro.medium.com/v2/resize:fit:802/1*VfTQdzq_oG6sZY2_HeRj5A.png)

![](https://miro.medium.com/v2/resize:fit:802/1*y51NsZiy-iXrHYYdPR7Q9Q.png)

![](https://miro.medium.com/v2/resize:fit:802/1*aZbW27bLMPaADw65kU6V8Q.png)

![](https://miro.medium.com/v2/resize:fit:802/1*KkPwQwzMIeWjVhND2YX8TA.png)

![](https://miro.medium.com/v2/resize:fit:802/1*lib2KrSVn3kpOXrhoF_UcQ.png)

## Security and Deployment Notes

- Store Docker Hub credentials and the TMDB API key in AWS Systems Manager Parameter Store.
- Use a Docker Hub access token instead of your account password.
- Restrict IAM permissions to the specific resources required by each AWS service.
- Do not commit credentials, API keys, private keys, or environment files.
- The TMDB API key is supplied through a Vite environment variable. Vite embeds this value in the frontend bundle, so it must be treated as publicly accessible. Apply appropriate restrictions through TMDB.
- The EC2 instance must have Docker installed, the CodeDeploy agent running, and an instance profile with access to the deployment artifacts.
- The Docker Hub repository `topnuch/netflix` must be publicly accessible to the EC2 instance, or the instance must be configured to authenticate before pulling the image.
- The application is exposed on port 8080.

# **DockerHub Repository**

![](https://miro.medium.com/v2/resize:fit:802/1*YMxMt339Ovym9DYCTbV88w.png)

* Just for Test

* `Pull` this Docker Image is locally using `docker run --name netflix -p 8080:80 topnuch/netflix:latest`

![](https://miro.medium.com/v2/resize:fit:802/1*84WPkjw5a1ddu8QS7Brx7g.png)

# **Build Artifact store in S3 Bucket**

In the CodeBuild console Click on Edit button -&gt; Artifacts -&gt; Type: “S3” -&gt; put Uplode Location.

# **Create CodeDeploy Application**

* Create Application and Compute platform is EC2/On-premises

Create a dedicated service role for CodeDeploy.

* Select **AWS service** as the trusted entity and choose **CodeDeploy** as the use case.
* For the EC2/On-Premises compute platform, attach the AWS-managed policy `AWSCodeDeployRole`.
* Use this role as the service role when creating the CodeDeploy deployment group.
* Do not attach broad EC2, S3, or CodeDeploy full-access policies to this role.

![](https://miro.medium.com/v2/resize:fit:802/1*Qy8myUrKBs2Mdz3zcYarnw.png)

# **Create EC2 instance**

Click Launch Instances

* `Amazon Linux` -&gt; `t2.micro`

* Create an IAM role with **EC2** as its trusted service and attach it to the instance as an instance profile.
* Give this role read-only access to the S3 bucket containing the CodePipeline deployment artifacts and the regional CodeDeploy resource-kit bucket.
* Replace `<AWS_REGION>` and `<ARTIFACT_BUCKET>` with your actual values. The resource-kit bucket name follows the `aws-codedeploy-<AWS_REGION>` pattern.

Example least-privilege policy:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": [
        "arn:aws:s3:::<ARTIFACT_BUCKET>",
        "arn:aws:s3:::aws-codedeploy-<AWS_REGION>"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:GetObjectVersion"
      ],
      "Resource": [
        "arn:aws:s3:::<ARTIFACT_BUCKET>/*",
        "arn:aws:s3:::aws-codedeploy-<AWS_REGION>/*"
      ]
    }
  ]
}
```

* If the artifact bucket uses a customer-managed KMS key, grant the instance role only the required `kms:Decrypt` permission on that key.
* Do not attach `AmazonEC2FullAccess`, `AmazonS3FullAccess`, or `AWSCodeDeployFullAccess` to the EC2 instance profile.

![](https://miro.medium.com/v2/resize:fit:516/1*UeYfAPx9TUTD-al36pMn5w.png)

* Give Role name -&gt; Click on Create Role

![](https://miro.medium.com/v2/resize:fit:802/1*UgsSUsPQB-IlWMeE7KTi0g.png)

* Give This Service Role here.

![](https://miro.medium.com/v2/resize:fit:802/1*IeX4BlMt9mAcCEP0SjNQ4Q.png)

![](https://miro.medium.com/v2/resize:fit:802/1*whbDYJoPyKt5jvg_TKDq2w.png)

* Add this Script to the User Data section.

* Or Just run it manually.

* For **Amazon Linux**:

Replace `<AWS_REGION>` with the Region where your CodeDeploy deployment is configured.

```bash
#!/bin/bash
set -e

REGION="<AWS_REGION>"

sudo yum update -y
sudo yum install -y docker ruby wget
sudo systemctl enable --now docker

cd /home/ec2-user
wget "https://aws-codedeploy-${REGION}.s3.${REGION}.amazonaws.com/latestv2/install"
chmod +x ./install
sudo ./install auto

sudo systemctl enable --now codedeploy-agent
sudo systemctl status codedeploy-agent
```

* For **Ubuntu Server**:

Replace `<AWS_REGION>` with the Region where your CodeDeploy deployment is configured.

```bash
#!/bin/bash
set -e

REGION="<AWS_REGION>"

sudo apt update
sudo apt install -y docker.io ruby-full wget
sudo systemctl enable --now docker

cd /home/ubuntu
wget "https://aws-codedeploy-${REGION}.s3.${REGION}.amazonaws.com/latestv2/install"
chmod +x ./install
sudo ./install auto

sudo systemctl enable --now codedeploy-agent
sudo systemctl status codedeploy-agent
```

* These examples use the CodeDeploy agent 2.x installer. The EC2 instance must have network access to the regional CodeDeploy resource-kit bucket.
* The CodeDeploy deployment scripts in this project run as `root`, so adding the EC2 user to the Docker group is not required for those scripts.

![](https://miro.medium.com/v2/resize:fit:802/1*M_gK-QozKKhGF2a69sqr-Q.png)

# **Create CodeDeploy Group**

* Create a CodeDeploy Group using the following Steps.

![](https://miro.medium.com/v2/resize:fit:802/1*qCR1ss5LljksU-eQU0SE3Q.png)

![](https://miro.medium.com/v2/resize:fit:802/1*NV8AWUIRLZn4Hh8RkthZ-A.png)

* Click On `Create Deployment`

* `Start Deployment`

![](https://miro.medium.com/v2/resize:fit:802/1*S9LeQEpcYgRHpSOTDkk_Qw.png)

# **Create CodePipeline**

* Step 1: Choose pipeline setting -&gt; PipelineName &gt; Service role

* Step 2: Add source stage -> GitHub (via GitHub App) -> Select the AWS CodeStar connection -> `muyiwadoes/netflix` -> `main` branch.

* Step 3: Add build stage -&gt; BuildProvider &gt; Region &gt; ProjectName &gt; Single build

* Step 4: Add deploy stage -&gt; DeployProvider &gt; Region &gt; AppName &gt; Deployment group

* Step 5: Review

![](https://miro.medium.com/v2/resize:fit:802/1*QeQ1src8x9U7AkoFMybm6g.png)

![](https://miro.medium.com/v2/resize:fit:802/1*wzOqHTKYqQhnVW8_pxHu8g.png)

# **CodeBuild History**

![](https://miro.medium.com/v2/resize:fit:802/1*v2g91Zb-6MrxGLpHUaEmWw.png)

**CodeDeploy**

![](https://miro.medium.com/v2/resize:fit:802/1*mjRCZCpzUQiTOGN4ZwpoIg.png)

# **CodeDeploy History**

![](https://miro.medium.com/v2/resize:fit:802/1*Rv0iMnCaXH4xl5tDKGmDSQ.png)

# **Output**

![](https://miro.medium.com/v2/resize:fit:1146/1*AXXMABbwjT5zFi5zibzP5A.png)

## Author

**Muyiwa Idowu**

- **GitHub:** https://github.com/muyiwadoes
- **Docker Hub:** https://hub.docker.com/u/topnuch
- **Project repository:** https://github.com/muyiwadoes/netflix

## ⭐ Support the Project

If you found this helpful, consider **starring** ⭐ the repository and sharing it with your network! 🚀
