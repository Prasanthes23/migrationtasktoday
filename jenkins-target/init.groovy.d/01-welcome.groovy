import jenkins.model.*
import org.jenkinsci.plugins.workflow.job.WorkflowJob
import org.jenkinsci.plugins.workflow.cps.CpsFlowDefinition

if (Jenkins.instance.getItem('migration-welcome') != null) return

def job = Jenkins.instance.createProject(WorkflowJob, 'migration-welcome')
job.description = 'Starter job — candidate replaces this with migrated pipelines'
job.definition = new CpsFlowDefinition('''
pipeline {
    agent any
    stages {
        stage('Welcome') {
            steps {
                echo 'Target Jenkins is ready. Migrate from http://localhost:8081'
                echo 'See SKILLS_TEST.md for tasks.'
            }
        }
    }
}
''', true)
job.save()
println 'Created target job: migration-welcome'
