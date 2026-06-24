// Seed pipeline jobs from mounted repo Jenkinsfiles (migration from UI config → repo Jenkinsfiles)
import jenkins.model.*
import org.jenkinsci.plugins.workflow.job.WorkflowJob
import org.jenkinsci.plugins.workflow.cps.CpsFlowDefinition
import com.cloudbees.hudson.plugins.folder.Folder

def jenkins = Jenkins.instance
def reposRoot = new File('/var/jenkins_repos')

def ensureFolder(String path) {
    def parts = path.split('/')
    def current = jenkins
    parts.each { part ->
        if (!part) return
        def f = current.getItem(part)
        if (f == null) {
            f = current.createProject(Folder, part)
            f.description = "Migrated to Nutanix cluster"
        }
        current = f
    }
    return current
}

def createPipelineJob(parent, String name, File jenkinsfile) {
    if (parent.getItem(name) != null) return
    def job = parent.createProject(WorkflowJob, name)
    job.description = "Pipeline from ${jenkinsfile.path}"
    def script = jenkinsfile.text
    job.definition = new CpsFlowDefinition(script, true)
    job.save()
    println "Created pipeline: ${parent.fullName}/${name}"
}

ensureFolder('velo3d')
def velo3d = jenkins.getItem('velo3d')
ensureFolder('velo3d/python')
def pythonFolder = jenkins.getItem('velo3d/python')

createPipelineJob(velo3d, 'assure', new File(reposRoot, 'assure/Jenkinsfile'))

['log_tools', 'producibility-analysis', 'pyveloprint', 'bam-powderbed-anomaly-image-segmentation'].each { repo ->
    createPipelineJob(pythonFolder, repo, new File(reposRoot, "${repo}/Jenkinsfile"))
}

createPipelineJob(jenkins, 'migration-status', new File(reposRoot, '_shared/migration-status.Jenkinsfile'))

jenkins.save()
