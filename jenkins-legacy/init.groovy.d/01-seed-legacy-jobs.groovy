import jenkins.model.*
import org.jenkinsci.plugins.workflow.job.WorkflowJob
import org.jenkinsci.plugins.workflow.cps.CpsFlowDefinition
import com.cloudbees.hudson.plugins.folder.Folder

// Assure pipeline — lives in Jenkins UI, not in git (Piece 3)
if (Jenkins.instance.getItem('assure-legacy-ui') == null) {
    def assure = Jenkins.instance.createProject(WorkflowJob, 'assure-legacy-ui')
    assure.description = 'LEGACY UI pipeline — candidate moves this to repos/assure/Jenkinsfile'
    assure.definition = new CpsFlowDefinition('''
pipeline {
    agent any
    triggers { pollSCM('H/15 * * * *') }
    environment {
        REGISTRY = credentials('legacy-assure-registry')
    }
    stages {
        stage('Build (on master — bad practice)') {
            steps {
                echo 'Legacy assure build — uses Docker on controller'
                sh 'test -d /var/jenkins_repos/assure && ls /var/jenkins_repos/assure || echo "(mount repos/ to see assure code)"'
            }
        }
        stage('Test') {
            steps {
                echo 'Would run container tests here'
            }
        }
    }
}
''', true)
    assure.save()
    println 'Created legacy job: assure-legacy-ui'
}

// Python repos — build only, no CI gates (Piece 5 source)
def pythonFolder = Jenkins.instance.getItem('legacy-python')
if (pythonFolder == null) {
    pythonFolder = Jenkins.instance.createProject(Folder, 'legacy-python')
    pythonFolder.description = 'Legacy Python repos — no lint/scan gates yet'
    pythonFolder.save()
}

['log_tools', 'producibility-analysis', 'pyveloprint', 'bam-powderbed-anomaly-image-segmentation'].each { repo ->
    if (pythonFolder.getItem(repo) != null) return
    def job = pythonFolder.createProject(WorkflowJob, repo)
    job.description = "Legacy ${repo} — build only, no Python CI"
    job.definition = new CpsFlowDefinition("""
pipeline {
    agent any
    triggers { pollSCM('H/30 * * * *') }
    stages {
        stage('Build') {
            steps {
                echo 'Legacy ${repo} — candidate adds ruff, black, osv-scanner on target'
                sh 'python3 --version 2>/dev/null || echo no python on controller'
            }
        }
    }
}
""", true)
    job.save()
    println "Created legacy job: legacy-python/${repo}"
}

Jenkins.instance.save()
