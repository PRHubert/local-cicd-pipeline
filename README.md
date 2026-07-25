# Local CI/CD Pipeline: Git → Jenkins → Docker → Terraform

This repo hosts a small Flask app plus everything needed to build and deploy
it automatically: a `Dockerfile`, a `Jenkinsfile`, and Terraform config using
the `kreuzwerker/docker` provider.

## Repo layout

```
.
├── Dockerfile
├── Jenkinsfile
├── app/
│   ├── app.py
│   └── requirements.txt
└── terraform/
    ├── main.tf
    └── variables.tf
```

## Local setup, step by step

### 1. Run Jenkins in Docker, with access to the host's Docker daemon

The key trick for "Docker hosting Jenkins, and Jenkins driving Docker" is
mounting the host's Docker socket into the Jenkins container so Jenkins can
issue `docker build` / `docker run` commands against the same Docker
daemon the host uses (Docker-outside-of-Docker).

```bash
docker volume create jenkins_home

docker run -d --name jenkins \
  -p 8080:8080 -p 50000:50000 \
  -v jenkins_home:/var/jenkins_home \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v $(which docker):/usr/bin/docker \
  --group-add $(stat -c '%g' /var/run/docker.sock) \
  jenkins/jenkins:lts
```

Notes:
- Mounting `docker.sock` gives the Jenkins container the ability to talk to
  the **host's** Docker daemon — any container Jenkins starts is actually a
  sibling container on the host, not nested inside Jenkins.
- Mounting the `docker` binary avoids having to install the Docker CLI
  inside the Jenkins image.
- `--group-add` with the socket's group id avoids permission-denied errors
  when Jenkins (running as its own user) tries to use the socket.

Get the initial admin password and finish setup at `http://localhost:8080`:

```bash
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
```

### 2. Install Terraform inside the Jenkins container

Since the pipeline runs `terraform init` / `terraform apply` as a Jenkins
build step, Terraform needs to be available on the Jenkins agent (the
Jenkins container itself, if using `agent any`):

```bash
docker exec -u root jenkins bash -c "
  apt-get update && apt-get install -y wget unzip &&
  wget https://releases.hashicorp.com/terraform/1.9.0/terraform_1.9.0_linux_amd64.zip &&
  unzip terraform_1.9.0_linux_amd64.zip -d /usr/local/bin &&
  rm terraform_1.9.0_linux_amd64.zip
"
```

Verify:

```bash
docker exec jenkins terraform -version
docker exec jenkins docker -v
```

### 3. Install Jenkins plugins

From **Manage Jenkins → Plugins**, install:
- Git plugin
- Pipeline plugin (usually installed by default with the "suggested
  plugins" set)

### 4. Create the pipeline job

1. New Item → Pipeline → name it (e.g., `local-cicd-pipeline`).
2. Under **Pipeline**, choose "Pipeline script from SCM."
3. SCM: Git. Enter your GitHub repo URL (and credentials if the repo is
   private).
4. Script Path: `Jenkinsfile` (default, already correct since it's at repo
   root).
5. Save. The `pollSCM('H/2 * * * *')` trigger defined in the Jenkinsfile
   itself handles automatic polling every 2 minutes — no separate webhook
   or GitHub network access needed, which sidesteps the usual
   localhost-can't-be-reached-by-GitHub problem.

### 5. Trigger a build

Push a commit to the repo. Within 2 minutes, Jenkins should detect the
change (via SCM polling) and automatically start a build that:

1. Checks out the repo.
2. Runs `docker build -t my-pipeline-app:latest .` to build the app image.
3. Runs `terraform init` and `terraform apply -auto-approve` in
   `terraform/`, which deploys the freshly built image as a container.

### 6. Verify the deployed app

```bash
docker ps                     # should show my-pipeline-app running
curl http://localhost:8081    # or open in a browser
```

Every new commit rebuilds the image and Terraform replaces the running
container with the new one on the next scheduled poll.

## How Terraform ties into Docker here

`terraform/main.tf` uses the `kreuzwerker/docker` provider, which talks to
the same local Docker daemon (via `/var/run/docker.sock`) that Jenkins used
to build the image. The `docker_image` resource references the image
Jenkins just built by name/tag, and `docker_container` deploys it, exposing
port 5000 in the container as port 8081 on the host (configurable in
`terraform/variables.tf`).

## Adjusting the exposed port

Edit `terraform/variables.tf` and change `host_port` if 8081 is already in
use on your machine.
