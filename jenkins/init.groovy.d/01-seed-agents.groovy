// Seed agent nodes after Jenkins starts (demo: static agents via JNLP)
import jenkins.model.*
import hudson.model.*
import hudson.slaves.*

def jenkins = Jenkins.instance

def ensureNode(String name, String label, int executors = 2) {
    if (jenkins.getNode(name) != null) return
    def launcher = new JNLPLauncher(true)
    def node = new DumbSlave(
        name,
        "Demo agent — ${label}",
        "/home/jenkins/agent",
        executors.toString(),
        Node.Mode.NORMAL,
        label,
        launcher,
        new RetentionStrategy.Always(),
        new LinkedList()
    )
    jenkins.addNode(node)
    println "Created agent node: ${name} [${label}]"
}

ensureNode("linux-preprint-01", "linux preprint docker", 2)
ensureNode("windows-print-preprint-01", "windows print preprint", 2)
