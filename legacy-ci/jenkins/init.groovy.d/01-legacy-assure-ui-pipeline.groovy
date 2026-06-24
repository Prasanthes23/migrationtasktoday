// Legacy assure pipeline — configured in Jenkins UI (NOT in repo Jenkinsfile).
// Candidate task: extract this logic into repos/assure/Jenkinsfile on the Nutanix cluster.

import jenkins.model.*
import org.jenkinsci.plugins.workflow.job.WorkflowJob
import org.jenkinsci.plugins.workflow.cps.CpsFlowDefinition

def jenkins = Jenkins.instance
if (jenkins.getItem('assure-legacy-ui') != null) return

def job = jenkins.createProject(WorkflowJob, 'assure-legacy-ui')
job.description = 'LEGACY: UI-managed assure pipeline — migrate to repo Jenkinsfile'

def script = '''
pipeline {
    agent any

    environment {
        IMAGE_NAME = 'assure-legacy'
        REGISTRY_CREDS = credentials('legacy-assure-registry')
    }

    triggers {
        pollSCM('H/15 * * * *')
    }

    stages {
        stage('Build on master (legacy — bad)') {
            steps {
                dir('/var/jenkins_repos/assure') {
                    sh """
                        cat > Dockerfile.build <<'EOF'
FROM python:3.12-slim
WORKDIR /app
COPY . .
RUN pip install --no-cache-dir -r requirements.txt 2>/dev/null || pip install flask
CMD [\\"python\\", \\"-m\\", \\"assure.app\\"]
EOF
                        docker build -f Dockerfile.build -t ${IMAGE_NAME}:${BUILD_NUMBER} .
                    """
                }
            }
        }
        stage('Test') {
            steps {
                sh 'docker run --rm ${IMAGE_NAME}:${BUILD_NUMBER} python -c "import assure; print(assure.__version__)"'
            }
        }
    }
}
'''

job.definition = new CpsFlowDefinition(script, true)
job.save()
println 'Created legacy UI pipeline: assure-legacy-ui'
