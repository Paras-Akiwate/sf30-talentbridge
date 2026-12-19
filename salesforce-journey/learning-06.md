# Day 6 – Record-Triggered Flow: Automated Interview Reminder

## Objective

Build an automated interview reminder system in Salesforce. Whenever an Application moves to the **Interview** stage, Salesforce should automatically create a high-priority Task assigned to the Job Opening owner, with a due date two days later.

## 1. Concepts Learned

- **Record-Triggered Flow:** Automatically starts when a record is created or updated.
- **Entry Conditions:** Control when a flow should execute.
- **Get Records:** Retrieves related records from Salesforce.
- **Create Records:** Creates new Salesforce records automatically.
- **Formula Resource:** Calculates values dynamically.
- **Task Automation:** Creates follow-up activities without manual intervention.

## 2. Implementation

### A. Created Record-Triggered Flow

- Flow Label: `Interview Reminder`
- Object: Application
- Trigger: A record is created or updated.
- Entry Condition: Stage Equals Interview.
- When to Run: Only when a record is updated to meet the condition requirements.
- Optimize for: Actions and Related Records.

### B. Get Job Opening

Added a Get Records element to retrieve the Job Opening related to the triggering Application.

- Object: Job Opening
- Filter: Record ID Equals Triggering Application → Job Opening
- Records Stored: Only the first record.
- Storage: Automatically store all fields.

This allowed the flow to retrieve the Job Opening owner's ID for Task assignment.

### C. Created Formula Resource

Created a Formula resource to calculate the Task due date.

- API Name: `Interview_Due_Date`
- Data Type: Date
- Formula:

```text
TODAY() + 2
```

### D. Create Interview Task

Added a Create Records element to create one Task with the following field values:

| Field | Value |
|---|---|
| Subject | Schedule_Interview |
| Related To ID | Triggering Application → Record ID |
| Assigned To ID | Get Job Opening → Owner ID |
| Priority | High |
| Due Date Only | Interview_Due_Date |

The Subject value was stored using a Constant resource named `Schedule_Interview`.

### E. Activated the Flow

Saved and activated the `Interview Reminder` flow.

## 3. Testing and Verification

### Test 1: Application moved to Interview

- Opened APP-0001 (Priya Sharma).
- Changed Stage from Applied to Interview.
- Saved the record.
- Verified that Salesforce automatically created a Task.

**Result:** Passed.

### Test 2: Task Details

Verified the created Task:

- Subject: Schedule interview
- Assigned To: Paras Akiwate
- Priority: High
- Due Date: 21/12/2026
- Related To: APP-0001

**Result:** Passed.

### Test 3: Duplicate Prevention

Saved APP-0001 again without changing its Interview stage.

**Result:** No duplicate Task was created.

### Test 4: Bonus – Application Not in Interview

Checked APP-0002 (Arjun Reddy), which remained in the Applied stage.

**Result:** No interview reminder Task was created.

## 4. Challenges Faced

The main challenge was retrieving the Job Opening owner's ID directly from the triggering Application.

The relationship field was not directly available in the resource picker, so I added a Get Records element to retrieve the related Job Opening and then used its Owner ID.

This helped me understand how Salesforce Flow can retrieve related records and use their fields in subsequent elements.

## 5. Key Learnings

- How to build and activate a Record-Triggered Flow.
- How to configure entry conditions.
- How to retrieve related records using Get Records.
- How to create Tasks automatically using Create Records.
- How to use Formula resources for date calculations.
- How to prevent unnecessary duplicate automation by choosing the correct flow trigger behaviour.

## 6. Screenshots

1. `Day6_01_Flow_Start.png`
2. `Day6_02_Get_Job_Opening.png`
3. `Day6_03_Create_Task_Mappings.png`
4. `Day6_04_Activated_Flow.png`
5. `Day6_05_Activity_Timeline.png`
6. `Day6_06_Task_Details.png`
7. `Day6_07_No_Task_Bonus.png`

---

**Day 6 Status: Completed**

Built and tested an automated interview reminder system using Salesforce Record-Triggered Flow.

**Challenge:** #PermiesIntelliSF30  
**Project:** TalentBridge – Recruitment Management System
