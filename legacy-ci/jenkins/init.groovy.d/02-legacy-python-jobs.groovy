// Legacy Python repos — no lint/osv-scanner/format gates (candidate adds these on Nutanix).

import jenkins.model.*
import org.jenkinsci.plugins.workflow.job.WorkflowJob
import org.jenkinsci.plugins.workflow.cps.CpsFlowDefinition
import com.cloudbees.hudson.plugins.folder.Folder

def jenkins = Jenkins.instance

def ensureFolder(String name) {
    def f = jenkins.getItem(name)
    if (f == null) {
        f = jenkins.createProject(Folder, name)
    }
    return f
}

def createLegacyJob(parent, String name) {
    if (parent.getItem(name) != null) return
    def job = parent.createProject(WorkflowJob, name)
    job.description = "LEGACY: build only — no Python CI gates"
    job.definition = new CpsFlowDefinition("""
pipeline {
    agent any
    triggers { pollSCM('H/30 * * * *') }
    stages {
        stage('Build') {
            steps {
                echo 'Legacy ${name} — no ruff/black/osv-scanner'
                sh 'python3 --version || true'
            }
        }
    }
}
""", true)
    job.save()
}

def pythonFolder = ensureFolder('legacy-python')
['log_tools', 'producibility-analysis', 'pyveloprint', 'bam-powderbed-anomaly-image-segmentation'].each { repo ->
    createLegacyJob(pythonFolder, repo)
}

jenkins.save()
