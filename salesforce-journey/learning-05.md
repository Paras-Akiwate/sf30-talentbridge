# Day 5 — Field-Level Security & Permission Sets

## Challenge
PermiesIntelli Salesforce 30-Day Challenge — Day 5

## Project
TalentBridge — Recruitment Management System

## Objective

Configure different access levels for Hiring Managers and Recruiters.

- Hiring Managers can view recruitment records but cannot change an application's Stage.
- Recruiters can create and edit recruitment records, including changing Application Stage.

## 1. Created Hiring Manager User

Created a separate Salesforce user for testing:

- Name: Hiring Manager
- User License: Salesforce
- Profile: Standard User
- Active: Yes

This allowed me to test the application from a different user's perspective.

## 2. Configured Field-Level Security

Updated Field-Level Security for the Application object's Stage field.

For the Standard User profile:

- Visible: Enabled
- Read-Only: Enabled

This allows Hiring Managers to view the Stage field but prevents them from editing it through their profile permissions.

## 3. Created TB Hiring Manager Permission Set

Created a permission set named `TB Hiring Manager`.

Configured object permissions:

| Object | Read | Create | Edit | Delete |
|---|---|---|---|---|
| Job Openings | Yes | No | No | No |
| Candidates | Yes | No | No | No |
| Applications | Yes | No | No | No |

Assigned this permission set to the Hiring Manager user.

## 4. Created TB Recruiter Permission Set

Created another permission set named `TB Recruiter`.

Configured object permissions:

| Object | Read | Create | Edit | Delete |
|---|---|---|---|---|
| Job Openings | Yes | Yes | Yes | No |
| Candidates | Yes | Yes | Yes | No |
| Applications | Yes | Yes | Yes | No |

Under Application Field Permissions, configured the Stage field:

- Read Access: Enabled
- Edit Access: Enabled

This gives recruiters permission to update an application's Stage.

## 5. Tested Permissions

I tested both permission sets using the same Hiring Manager user.

### Test 1 — Hiring Manager

- Logged in as Hiring Manager.
- Opened the Applications list.
- Viewed APP-0001.
- Confirmed that the Stage field was visible but not editable.

**Result:** Passed.

### Test 2 — Recruiter

- Temporarily assigned `TB Recruiter` to the same user.
- Logged in again as Hiring Manager.
- Opened APP-0001.
- Confirmed that the Stage field became editable.

**Result:** Passed.

### Test 3 — Removed Recruiter Permission

Removed `TB Recruiter` from the user and logged in again.

Confirmed that the Stage field returned to read-only.

**Result:** Passed.

## 6. Bonus — Login Access Policies

Initially, I could not see the Login link next to the Hiring Manager user.

I explored Setup → Login Access Policies and enabled:

`Administrators Can Log in as Any User`

After saving, the Login link became available next to the user record.

This made it easier to test permissions without needing separate login credentials each time.

## Key Learnings

1. Field-Level Security controls whether users can view or edit individual fields.
2. Permission Sets provide additional permissions without creating separate profiles for every job role.
3. Object permissions control access to records and actions such as Read, Create, Edit, and Delete.
4. Permission Sets can grant additional field access.
5. Testing with different user permissions helps verify whether security settings work as expected.
6. Login Access Policies can help administrators test the application from another user's perspective.

### Connection with Java

This task reminded me of access modifiers and role-based access control in Java applications.

Just as applications restrict certain operations based on user roles, Salesforce uses Profiles, Permission Sets, and Field-Level Security to control access.

## Screenshots

Screenshots are stored in the `screenshot-day-05` folder.

- `Day5_01_Hiring_Manager_User.png`
- `Day5_02_Stage_Field_Level_Security.png`
- `Day5_03_TB_Hiring_Manager_Permissions.png`
- `Day5_04_Hiring_Manager_Assignment.png`
- `Day5_05_TB_Recruiter_Object_Permissions.png`
- `Day5_06_TB_Recruiter_Stage_Edit_Access.png`
- `Day5_07_Hiring_Manager_Stage_Read_Only.png`
- `Day5_08_Recruiter_Stage_Editable.png`

## Conclusion

Day 5 helped me understand how Salesforce manages access for different job roles.

I learned how Profiles, Permission Sets, Object Permissions, and Field-Level Security work together to protect recruitment data while allowing users to perform only the operations they are authorized to do.

**Next:** Day 6 — Continuing the Salesforce learning journey.

#PermiesIntelliSF30 #Salesforce #LearningInPublic
