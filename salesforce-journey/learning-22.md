# Day 22 — Your App as Code

## Objective

Convert the TalentBridge Salesforce application into a local Salesforce DX project, retrieve metadata from the Developer Org, and store the project in GitHub.

## 1. Development Environment Setup

Installed and verified the required development tools:

- Java JDK 21.0.11 LTS
- Salesforce CLI 2.162.7
- Git 2.54.0
- Visual Studio Code
- Salesforce Extension Pack
- Salesforce Code Analyzer CLI Plugin 5.17.0

## 2. Generate Salesforce Project

Opened the existing GitHub repository:

```bash
cd ~/Desktop/sf30-talentbridge
```

Generated a Salesforce DX project:

```bash
sf project generate --name talentbridge
```

This created the Salesforce project structure inside the existing repository.

Important folders:

- `force-app/main/default/classes` — Apex classes
- `force-app/main/default/triggers` — Apex triggers
- `force-app/main/default/objects` — Custom objects and fields
- `force-app/main/default/flows` — Salesforce Flows
- `force-app/main/default/permissionsets` — Permission Sets

## 3. Connect Salesforce Developer Org

Entered the project folder:

```bash
cd talentbridge
```

Connected the Developer Org:

```bash
sf org login web --alias tb-dev --set-default
```

Verified the connection:

```bash
sf org display --target-org tb-dev
```

The org was successfully connected using the alias `tb-dev`.

## 4. Retrieve Salesforce Metadata

Retrieved metadata from the connected Salesforce Org.

**Apex Classes, Triggers and Flow**

```bash
sf project retrieve start -m ApexClass -m ApexTrigger -m "Flow:Interview_Reminder"
```

**Permission Sets**

```bash
sf project retrieve start -m "PermissionSet:TB_Hiring_Manager" -m "PermissionSet:TB_Recruiter"
```

**Main Custom Objects**

```bash
sf project retrieve start -m "CustomObject:Job_Opening__c" -m "CustomObject:Candidate__c" -m "CustomObject:Application__c"
```

**Error Log, Recruiting Settings and Account**

```bash
sf project retrieve start -m "CustomObject:Error_Log__c" -m "CustomObject:Recruiting_Setting__mdt" -m "CustomObject:Account"
```

**Custom Tabs, Custom Metadata and Remote Site Settings**

```bash
sf project retrieve start -m CustomTab -m CustomMetadata -m "RemoteSiteSetting:PostalPinCode"
```

All five retrieval operations completed successfully.

## 5. Git Commit and Push

Returned to the repository root:

```bash
cd ..
```

Checked the changes:

```bash
git status --short
```

Staged the Salesforce project:

```bash
git add talentbridge/
```

Created the main project commit:

```bash
git commit -m "TalentBridge recruitment app: Days 1-21"
```

Pushed the project to GitHub:

```bash
git push
```

The Salesforce project was successfully uploaded to GitHub.

Repository: https://github.com/Paras-Akiwate/sf30-talentbridge

## 6. Bonus — Deploy a Single Apex Class

Added a comment above the class declaration in `ApplicationTriggerHandler.cls`:

```java
// Handles application trigger operations for the TalentBridge recruitment app.
```

Deployed only the modified Apex class:

```bash
sf project deploy start --source-dir force-app/main/default/classes/ApplicationTriggerHandler.cls --target-org tb-dev
```

**Deployment Result:** Succeeded

Only one Apex class was deployed. Tests were skipped because the change was comment-only.

Committed and pushed the bonus change:

```bash
git add talentbridge/force-app/main/default/classes/ApplicationTriggerHandler.cls

git commit -m "Add comment to ApplicationTriggerHandler"

git push
```

Bonus commit: `3266887`

## 7. Key Learnings

- Understood the Salesforce DX project structure.
- Learned how to connect a Salesforce Developer Org using Salesforce CLI.
- Retrieved specific metadata components from an org.
- Understood how Salesforce metadata is represented as local files.
- Used Git to stage, commit and push the Salesforce project.
- Learned how to deploy an individual Apex class instead of deploying the complete project.
- Understood how local source changes can be managed and version-controlled.

## 8. Challenges Faced

- Setting up the Salesforce development environment.
- Understanding the difference between the Git repository root and the Salesforce DX project folder.
- Retrieving metadata using specific component names.
- Fixing the invalid project workspace error by running the deployment command from the correct folder.
- Completing the single-file deployment and GitHub push.

## 9. Screenshots Checklist

- [ ] Day22_01_Development_Tools_Installed.png
- [ ] Day22_02_Salesforce_Project_Generated.png
- [ ] Day22_03_Salesforce_Org_Connected.png
- [ ] Day22_04_Salesforce_Org_Verified.png
- [ ] Day22_05_Apex_Triggers_Flow_Retrieved.png
- [ ] Day22_06_Permission_Sets_Retrieved.png
- [ ] Day22_07_Main_Custom_Objects_Retrieved.png
- [ ] Day22_08_ErrorLog_Settings_Account_Retrieved.png
- [ ] Day22_09_Tabs_Metadata_RemoteSite_Retrieved.png
- [ ] Day22_10_Git_Commit_Success.png
- [ ] Day22_11_GitHub_Push_Success.png
- [ ] Day22_12_Comment_Change.png
- [ ] Day22_13_Deploy_Success.png
- [ ] Day22_14_Bonus_Commit_Push.png

## Conclusion

Day 22 helped me understand how to move a Salesforce application from an org into a local development environment.

I learned how Salesforce metadata, Apex code, CLI commands and Git work together in a development workflow.

**Day 22 completed — TalentBridge is now available as a version-controlled Salesforce DX project on GitHub.**
