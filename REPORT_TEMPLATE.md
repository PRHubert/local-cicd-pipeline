# Local CI/CD Pipeline — Project Report

## 1. Group Members
- [First Last]
- [First Last]
- ...

## 2. GitHub Repository
[https://github.com/your-username/your-repo]

## 3. Local Setup Explanation

- **How Jenkins connects to the local Docker daemon:** Jenkins runs as a
  Docker container with the host's `/var/run/docker.sock` (and the `docker`
  CLI binary) mounted in, so `docker build` commands issued inside the
  Jenkins container act directly on the host's Docker engine
  (Docker-outside-of-Docker), rather than a nested Docker instance.
- **How the pipeline is triggered:** Jenkins polls the GitHub repo every 2
  minutes (`pollSCM('H/2 * * * *')` in the Jenkinsfile) instead of relying
  on an inbound webhook, since GitHub can't reach a webhook on localhost.
- **How Terraform deploys the app:** Terraform uses the `kreuzwerker/docker`
  provider against the same local Docker daemon. It references the image
  Jenkins just built (`my-pipeline-app:latest`) and creates/replaces a
  `docker_container` resource that runs it, publishing port 5000 to
  [host port, e.g. 8081].
- [Add any deviations from the default setup — e.g., different ports,
  different base app, different plugin versions, issues you ran into and
  how you fixed them.]

## 4. Verification Screenshots

- [ ] Screenshot of Jenkins build history showing a build automatically
      triggered by a commit (timestamps should show the poll → build
      happening without a manual "Build Now" click).
- [ ] Screenshot of the final application running successfully (e.g.
      `docker ps` output and/or the app loaded in a browser at
      `http://localhost:8081`).

## Checkbox Self-Assessment

- [ ] Git/GitHub — repo hosts app code, Dockerfile, Jenkinsfile, Terraform files
- [ ] Automated CI Trigger — Jenkins auto-builds on repo updates via SCM polling
- [ ] Jenkins (The Builder) — pipeline checks out repo, builds Docker image, runs terraform apply
- [ ] Terraform (The Deployer) — kreuzwerker/docker provider deploys the built image as a container
- [ ] Docker (The Runtime) — Docker hosts Jenkins and the deployed application
