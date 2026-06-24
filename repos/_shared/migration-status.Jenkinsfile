pipeline {
    agent none

    stages {
        stage('Migration checklist') {
            agent { label 'linux' }
            steps {
                echo '=== CI/CD Migration Demo — Nutanix Cluster ==='
                echo ''
                echo 'Piece 1: CI moved to Nutanix (Docker + persistent jenkins_home volume)'
                echo 'Piece 2: Pipelines on small agent pool + per-team secrets'
                echo 'Piece 3: assure → Jenkinsfile in repo (agent runs Docker, not master)'
                echo 'Piece 4: Windows print + preprint → single consolidated image'
                echo 'Piece 5: Python repos → lint / osv-scanner / format on changed files'
                echo ''
                sh 'docker ps 2>/dev/null || echo "(docker not available on this agent)"'
            }
        }

        stage('Agent pool') {
            parallel {
                stage('Linux preprint agent') {
                    agent { label 'linux' }
                    steps {
                        sh 'echo "Agent: $(hostname) — labels: linux preprint docker"'
                        sh 'python3 --version && ruff --version 2>/dev/null || true'
                    }
                }
                stage('Windows consolidated agent') {
                    agent { label 'windows' }
                    steps {
                        sh '/usr/local/bin/simulate-windows-build.sh'
                    }
                }
            }
        }
    }

    post {
        success {
            echo 'All migration demo checks passed. See docs/DEMO_WALKTHROUGH.md for the full tour.'
        }
    }
}
