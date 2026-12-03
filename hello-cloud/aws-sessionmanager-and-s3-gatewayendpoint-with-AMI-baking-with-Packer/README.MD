# AWS Session Manager S3 Gateway Endpoint and Packer

-AWS System Manager (SSM): Securely Connect and Manager EC2 Instance without SSH
-AWS S3 Gateway Endpoint : Allow Private EC2 Instance to access S3 Storage without using NAT/IGW through public 
-HashiCorp Packer        : Automatically build/bake custom AMI with required application and software

# Project Scenario

## Packer AMI and SSM Private Access Lab

- Use Packer to build a custom AMI from a public OS image.
- Remove the SSM Agent from the base OS while building the custom AMI.
- Launch EC2 instances in a private subnet using the custom AMI.
- Manage EC2 instances through AWS Systems Manager without SSH access.
- Use SSM VPC Interface Endpoints for private communication with Systems Manager.
- Since the custom AMI does not contain SSM Agent, EC2 must download and install it from S3.
- Use an S3 Gateway Endpoint to download the SSM Agent privately, without requiring public internet access through NAT Gateway or Internet Gateway.


## Packer (Hashicorp)

Packer is  Image as Code or Infrastructure as Code to to automatically build AMI
 -Languae : HCL or JSON
 -Purpose : Build reusuable machine images with pre-installed software and configuration
 -Output  : AWS AMI, Azure Image, Google Cloud Image, etc
 -Multi Cloud : Support thourgh builder plugins
 
### Instalaltion Pakcer Tool using asdf  
#### Verify asdf version
```
min-myat-ko@ubuntu$which asdf
/home/min-myat-ko/.local/bin/asdf

min-myat-ko@ubuntu$asdf version
v0.20.0 (revision 150aaf0)

```

* run *asdf pluging list all* command will automatically generation .asdf directory under home directory. 

```
min-myat-ko@ubuntu$asdf plugin list all | grep 'packer'
packer                                      https://github.com/asdf-community/asdf-hashicorp.git

min-myat-ko@ubuntu$asdf plugin add packer https://github.com/asdf-community/asdf-hashicorp.git

min-myat-ko@ubuntu$asdf list all packer
1.14.1
1.14.2
1.14.3
1.15.0
1.15.1
1.15.2
1.15.3
1.15.4
1.16.0
1.16.1
1.16.2
1.16.3


min-myat-ko@ubuntu$asdf install packer 1.16.3
Downloading packer version 1.16.3 from https://releases.hashicorp.com/packer/1.16.3/packer_1.16.3_linux_amd64.zip
-
-
-
Extracting packer archive

min-myat-ko@ubuntu$asdf set packer 1.16.3

min-myat-ko@ubuntu$packer version
Packer v1.16.3
```
## Pakcer Plugin Installation

Run below command

```min-myat-ko@ubuntu$packer plugins install github.com/hashicorp/amazon```

Output:

```
Installed plugin github.com/hashicorp/amazon v1.8.4 in "/home/min-myat-ko/.config/packer/plugins/github.com/hashicorp/amazon/packer-plugin-amazon_v1.8.4_x5.0_linux_amd64"
```
### Verify Packer Plugin Installed

```packer plugin installed```

```
min-myat-ko@ubuntu$packer plugin installed
/home/min-myat-ko/.config/packer/plugins/github.com/hashicorp/amazon/packer-plugin-amazon_v1.8.4_x5.0_linux_amd64
```

## Build AMI Using Packer

Reference: https://developer.hashicorp.com/packer/integrations/hashicorp/amazon/latest/components/builder/ebs

## Pakcer Configuration Files for Customer Profile, Account, Statement
### Customer Proifle include Docker Image for fake service and SSM Agnet with Systemd
[Pakcer HCL](./customer-profile-service-docker-ami/customer-profile-service-docker-aws-linuximage_.pkr.hcl)

[Variables.pkr.hcl](./customer-profile-service-docker-ami/variables.pkr.hcl)

[Variales.pkrvars.hcl](./customer-profile-service-docker-ami/variables.pkrvars.hcl)

*Systemd*

[customer-profile.env](./customer-profile-service-docker-ami/files/customer-profile.env)

[customer-profile.service](./customer-profile-service-docker-ami/files/customer-profile.service)


### Account include Docker Image of fake service and systemd without SSM Agent

[Packer HCL](./account-service-docker-ami/account-service-docker-aws-linuximage_.pkr.hcl)

[Variables.prk.hcl](./account-service-docker-ami/variables.pkr.hcl)

[variables.pkrvars.hcl](./account-service-docker-ami/variables.pkrvars.hcl)

*Systemd*

[account.env](./account-service-docker-ami/files/account.env)
[account.service](./account-service-docker-ami/files/account.service)

### Statement AMI include Docker Image of fake service and systemd without SSM Agent

[packer hcl](./statement-service-docker-ami/statement-service-docker-aws-linuximage_.pkr.hcl)

[variables.pkr.hcl](./statement-service-docker-ami/variables.pkr.hcl)

[variables.pkrvars.hcl](./statement-service-docker-ami/variables.pkrvars.hcl)

*systemd*

[statement.env](./statement-service-docker-ami/files/statement.env)
[statement.servcie](./statement-service-docker-ami/files/statement.service)

### Run below Command to build AMI for all 3 Images 

```cd statement-service-docker-ami```

```packer build -var-file="variables.pkrvars.hcl" .```



Output:

```
min-myat-ko@ubuntu$packer build -var-file="variables.pkrvars.hcl" .
amazon-ebs.ubuntu-image: output will be in this color.

==> amazon-ebs.ubuntu-image: Prevalidating any provided VPC information
==> amazon-ebs.ubuntu-image: Prevalidating AMI Name: min-myat-ko-ubuntu-no-ssm-agent-1796012707
==> amazon-ebs.ubuntu-image: Found Image ID: ami-013e55b262a9651ad
==> amazon-ebs.ubuntu-image: Creating temporary keypair: packer_6b0cfaa3-11c8-3e01-3008-15d45d8e398f
==> amazon-ebs.ubuntu-image: Creating temporary security group for this instance: packer_6b0cfaa3-0fe9-f2e1-4ef7-636f061e5437
==> amazon-ebs.ubuntu-image: Authorizing acces
****
----
Build 'amazon-ebs.ubuntu-image' finished after 4 minutes 21 seconds.

==> Wait completed after 4 minutes 21 seconds

==> Builds finished. The artifacts of successful builds are:
--> amazon-ebs.ubuntu-image: AMIs were created:
ap-southeast-1: ami-0616eac69ecbf3333
```

### Verification AMI Image

![AMI Images baked by Packer](./evidences/AMI%20Imauged%20bake%20by%20Packer.png)


### Lab Design 

![System Architecture Design Lab](./evidences/aws-session-manager-pakcer-s3-fake-services-design.png)

Lab Design: AWS Microservices Infrastructure with Terraform, Packer and Systems Manager
- Custom AMIs: Use Packer to bake Customer Profile, Account, and Statement AMIs with Fake Service (Docker Image). Keep SSM Agent in the Customer Profile AMI, but remove it from the Account and Statement AMIs.
- Network Infrastructure: Create VPC, public/private subnets, route tables, and Internet Gateway.
- Customer Profile Service: Deploy in a public subnet to allow direct internet access for testing (without an ALB).
- Account & Statement Services: Deploy in private subnets without direct public internet access.
- IAM & SSM: Configure IAM Role, SSM permissions, and Instance Profile to manage EC2 instances.
- VPC Endpoints: Use SSM Interface Endpoints to manage private EC2 instances without accessing SSM through the public internet.
- S3 Gateway Endpoint: Allow private access to S3 to download and install the SSM Agent without using NAT Gateway or Internet Gateway.
- User Data: Configure Fake Service environment variables for Customer Profile, Account, and Statement services.
- Upstream Configuration: Inject upstream service URLs automatically using Terraform.
- Security Groups: Create separate Security Groups for application services, Session Manager, and VPC Endpoints, following the Principle of Least Privilege by allowing only required ports.

### Terrafrom Configuration Files

[vpc](./fe-vpc.tf)

[Instances](./fe--instances.tf)

[providers](./providers.tf)

[s3 Gateway Ednpoint](./s3-gateway-endpoint.tf)

[Session Manager and VPC Endpoint](./session-manager.tf)

[Application Service Security Group](./application-sg.tf)

[Varialbes](./variables.tf)

[Version](./versions.tf)

[User Data of Customer-Profile](./userdata-customer-profile.sh.tftpl)

[User Data of Account](./userdata-account.sh.tftpl)

[User Data of Statement](./userdata-statement.sh.tftpl)

### Run Below Command

```
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply -auto-approve
```

## Verify the Session Manager Login

Use below command to login SSM and Verificaotin

```
aws ssm start-session --target i-079bc0a9888ce7840
aws ssm start-session --target i-01617a2ddd44bb04e
aws ssm start-session --target i-0e44cc8d82ac4b3c6
```

## Verfiy the Services

![Access to Customer Proifle Service](./evidences/Lab-Final-Services-Verfification.png)

## Verfication SSM Agnet Running

Use Below Command

```systemctl status amazon-ssm-agent```


Expected Output

![SSM Agenting Running](./evidences/verificatoin%20ssm%20agent%20running.png)

SSM Agent is installed through Snap, not through the Ubuntu .deb package.

```sudo snap services amazon-ssm-agent```

Expected Output:
```
$ sudo snap services amazon-ssm-agent
Service                            Startup  Current  Notes
amazon-ssm-agent.amazon-ssm-agent  enabled  active   -
```

## Destory and Cleanup 

```terrafrom destroy```
