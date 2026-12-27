#!/usr/bin/env bash
# Installs the pipeline plugins and creates the inventory-api job.
# Run after setup-ec2.sh. Usage: sudo bash configure-jenkins.sh <jenkins-url>
# The admin account keeps the password Jenkins generated in secrets/initialAdminPassword.
set -euo pipefail
JENKINS_URL="$1"
HOME_DIR=/var/lib/jenkins

plugin_manager=$(curl -fsSL -o /dev/null -w '%{url_effective}' https://github.com/jenkinsci/plugin-installation-manager-tool/releases/latest)
version="${plugin_manager##*/}"
curl -fsSL -o /opt/plugin-manager.jar \
  "https://github.com/jenkinsci/plugin-installation-manager-tool/releases/download/${version}/jenkins-plugin-manager-${version}.jar"
java -jar /opt/plugin-manager.jar --war /usr/share/java/jenkins.war \
  --plugin-download-directory "$HOME_DIR/plugins" \
  --plugins workflow-aggregator git pipeline-graph-view timestamper

install -d "$HOME_DIR/init.groovy.d"
cat > "$HOME_DIR/init.groovy.d/setup.groovy" <<G
import hudson.plugins.git.*
import jenkins.install.InstallState
import jenkins.model.*
import org.jenkinsci.plugins.workflow.cps.CpsScmFlowDefinition
import org.jenkinsci.plugins.workflow.job.WorkflowJob

def jenkins = Jenkins.get()
jenkins.setInstallState(InstallState.INITIAL_SETUP_COMPLETED)
def location = JenkinsLocationConfiguration.get()
location.url = '${JENKINS_URL}'
location.save()

if (jenkins.getItem('inventory-api') == null) {
    def scm = new GitSCM(
        GitSCM.createRepoList('https://github.com/AliNaqiKhan10/inventory-api.git', null),
        [new BranchSpec('*/main')], null, null, [])
    def job = jenkins.createProject(WorkflowJob, 'inventory-api')
    job.definition = new CpsScmFlowDefinition(scm, 'Jenkinsfile')
    job.save()
    job.scheduleBuild2(0)
}
G
chown -R jenkins:jenkins "$HOME_DIR/plugins" "$HOME_DIR/init.groovy.d"
systemctl restart jenkins
systemctl is-active jenkins
