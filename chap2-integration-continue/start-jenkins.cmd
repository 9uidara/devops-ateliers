@echo off
REM Lance Jenkins en local sur http://127.0.0.1:8080 (Windows, JDK 21)
REM Login : admin / mot de passe dans C:\Users\DELL\jenkins\home\secrets\adminPassword.txt
set JENKINS_HOME=C:\Users\DELL\jenkins\home
"C:\Program Files\Java\jdk-21\bin\java.exe" -Djenkins.install.runSetupWizard=false -jar C:\Users\DELL\jenkins\jenkins.war --httpPort=8080 --httpListenAddress=127.0.0.1


