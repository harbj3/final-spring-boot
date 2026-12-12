# Final Kubernetes Deployment

Jafar Harb

GitHub repository: https://github.com/harbj3/final-spring-boot

A Spring Boot hello world webapp that connects to MySQL, with Jenkins, Nexus,
MySQL and the webapp all running on Minikube.

## Project layout

- `src/` - Spring Boot code (HelloController, Message API, MySQL settings)
- `Dockerfile` - builds the webapp image
- `Jenkinsfile` - checks out the code, builds the jar, pushes it to Nexus
- `k8s/` - all the Kubernetes yaml files and `deploy.sh`

## Requirements

- Docker
- Minikube (tested with v1.39.0)
- kubectl

## Run everything

    cd k8s
    chmod +x deploy.sh
    ./deploy.sh

The script starts Minikube with 8 GB memory and 4 CPUs, builds the webapp
image, applies every yaml file, waits for each deployment, and then lists the
ConfigMaps, deployments, services, PV, PVC and pods.

## Images

| Component | Image |
|---|---|
| Jenkins | jenkins/jenkins:lts-jdk17 |
| Nexus | sonatype/nexus3:latest |
| MySQL | mysql:8.4 |
| Webapp | final-webapp:1 (built with `minikube image build -t final-webapp:1 .` from the project folder) |

## URLs

The Minikube IP is shown by `minikube ip` (it was 192.168.49.2 for me).

| Service | URL |
|---|---|
| Jenkins | http://192.168.49.2:32000 |
| Nexus | http://192.168.49.2:32081 |
| Webapp | http://192.168.49.2:30080 |
| Webapp health | http://192.168.49.2:30080/actuator/health |
| Webapp messages (MySQL) | http://192.168.49.2:30080/api/messages |

Inside the cluster, Jenkins reaches Nexus at `nexus:8081` and the webapp reaches
MySQL at `mysql-service:3306`.

## Apply and verify commands for each yaml file

Run these from the `k8s` folder.

| File | Apply command | Verify commands |
|---|---|---|
| mysql-configmap.yaml | `kubectl apply -f mysql-configmap.yaml` | `kubectl get configmap`, `kubectl describe configmap mysql-config` |
| pv.yaml | `kubectl apply -f pv.yaml` | `kubectl get pv`, `kubectl describe pv mysql-pv` |
| pvc.yaml | `kubectl apply -f pvc.yaml` | `kubectl get pvc`, `kubectl get pv` |
| mysql-deployment.yaml | `kubectl apply -f mysql-deployment.yaml` | `kubectl rollout status deployment/mysql`, `kubectl get pods`, `kubectl get service mysql-service`, `kubectl logs deployment/mysql` |
| nexus-deployment.yaml | `kubectl apply -f nexus-deployment.yaml` | `kubectl rollout status deployment/nexus`, `kubectl get pods`, `kubectl get service nexus` |
| jenkins-deployment.yaml | `kubectl apply -f jenkins-deployment.yaml` | `kubectl rollout status deployment/jenkins`, `kubectl get pods`, `kubectl get service jenkins` |
| webapp-deployment.yaml | `kubectl apply -f webapp-deployment.yaml` | `kubectl rollout status deployment/webapp`, `kubectl get pods`, `kubectl logs deployment/webapp` |
| service.yaml | `kubectl apply -f service.yaml` | `kubectl get service webapp-service`, `kubectl get endpoints webapp-service` |

## Jenkins setup

1. Get the first password:
   `kubectl exec deployment/jenkins -- cat /var/jenkins_home/secrets/initialAdminPassword`
2. Open Jenkins, install suggested plugins, and create the admin user.
3. Install the **Nexus Artifact Uploader** plugin.
4. Under Manage Jenkins > Tools, add Maven named `3.9.11` (version 3.9.11).
5. Add a Username with password credential with the ID `nexus-creds` for the Nexus admin user.
6. Create a Pipeline job using Pipeline script from SCM, Git,
   `https://github.com/harbj3/final-spring-boot.git`, branch `*/main`, script path `Jenkinsfile`.
7. Click Build Now. The jar is uploaded to the `maven-releases` repository in Nexus.

## Nexus setup

1. Get the first password:
   `kubectl exec deployment/nexus -- cat /nexus-data/admin.password`
2. Open Nexus, sign in as admin, and set a new password.

## Testing the webapp and MySQL

    curl http://192.168.49.2:30080/
    curl http://192.168.49.2:30080/actuator/health
    curl -X POST http://192.168.49.2:30080/api/messages -H 'Content-Type: application/json' -d '{"content":"hello from jafar"}'
    curl http://192.168.49.2:30080/api/messages

Check the row in MySQL:

    kubectl exec deployment/mysql -- sh -c 'MYSQL_PWD="$MYSQL_PASSWORD" mysql -h 127.0.0.1 -u "$MYSQL_USER" "$MYSQL_DATABASE" -e "SELECT id, content FROM messages;"'

Note: the passwords in mysql-configmap.yaml are practice passwords for this class
project. In a real project they would go in a Kubernetes Secret.
