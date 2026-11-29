# AWS Session Manager without VPC Endpoint
In AWS SSM with VPC Endpoint, we don't requrie to access public using nat gateway and internet gateway. 
However, we can still using aws session manger without vpc endpoint. In order to use this, we require nat gateway and internet gateway

## Why use aws Session Manager

SSM (AWS System Manager) allows securly access and manage to EC2 instance without SSH Keys or opening inbound SSH Port 22. Improving Security and simplifying instance administration. 

### Risk of SSH
-Long-lived Credentials 
-Limited traceability
-Credentials Management Overhead
-Difficult Access Organization
-Open Inbound Port
-Key Comproise Risks
-Multiple Access Revocation
-Operation Overhead

## How SSM Work?
![SSM-Agent_Workflow](SSM-Agent-and-SSM-Workflow.drawio.png)

### Project Architecture

https://excalidraw.com/#json=asOgsAOcPnGM7z56rBENm,VLRTuexKYaS4QMkHo3-euw