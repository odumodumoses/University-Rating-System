# Academic Evaluation Hub - Blockchain Course Feedback Platform

A comprehensive blockchain-based academic evaluation system that provides transparent, tamper-proof course feedback mechanisms for educational institutions.

## Overview

The Academic Evaluation Hub is a smart contract built on the Stacks blockchain that enables educational institutions to manage courses, track student enrollments, and collect anonymous evaluations while ensuring data integrity, preventing duplicate submissions, and maintaining proper access controls for instructors and administrators.

## Key Features

- **Transparent Course Management**: Create and manage academic courses with instructor assignments
- **Secure Student Enrollment**: Track student enrollment status for evaluation eligibility
- **Tamper-Proof Evaluations**: Submit and store course evaluations on the blockchain
- **Duplicate Prevention**: Ensure each student can only submit one evaluation per course
- **Real-Time Analytics**: Generate comprehensive course performance reports
- **Access Control**: Role-based permissions for administrators and instructors
- **Rating Aggregation**: Calculate weighted average ratings for courses

## System Architecture

### Data Structures

#### Course Database
- Course identifier (unique)
- Course name (max 100 characters)
- Assigned instructor
- Evaluation acceptance status

#### Student Feedback Storage
- Numerical rating (1-5 scale)
- Written feedback (max 500 characters)
- Submission timestamp
- Student and course identifiers

#### Enrollment Tracking
- Student enrollment status per course
- Course and student mapping

#### Performance Metrics
- Cumulative rating sum
- Total submission count
- Average rating calculation

## System Constants

- **Rating Range**: 1-5 (inclusive)
- **Course Title Limit**: 100 characters
- **Feedback Limit**: 500 characters

## Error Codes

| Code | Description |
|------|-------------|
| 100 | Unauthorized Access |
| 101 | Course Does Not Exist |
| 102 | Course Already Exists |
| 103 | Insufficient Permissions |
| 104 | Invalid Rating Range |
| 105 | Evaluation Already Exists |
| 106 | Student Not Enrolled |
| 107 | Evaluations Closed |
| 108 | Invalid Input Data |
| 109 | Invalid Course Identifier |

## Core Functions

### Administrative Functions

#### `initialize-academic-course`
Creates a new course in the system.
- **Access**: Administrator only
- **Parameters**: Course title (string-ascii 100)
- **Returns**: Course identifier (uint)

#### `reassign-course-instructor`
Changes the instructor assigned to a course.
- **Access**: Administrator only
- **Parameters**: Course identifier, new instructor address
- **Returns**: Success boolean

#### `modify-evaluation-acceptance`
Enables or disables evaluation submissions for a course.
- **Access**: Administrator or course instructor
- **Parameters**: Course identifier, acceptance status
- **Returns**: Success boolean

### Enrollment Management

#### `register-student-enrollment`
Enrolls a student in a course, making them eligible to submit evaluations.
- **Access**: Administrator or course instructor
- **Parameters**: Course identifier, student address
- **Returns**: Success boolean

#### `remove-student-enrollment`
Removes student enrollment from a course.
- **Access**: Administrator or course instructor
- **Parameters**: Course identifier, student address
- **Returns**: Success boolean

### Evaluation Submission

#### `process-course-evaluation`
Submits a course evaluation with rating and feedback.
- **Access**: Enrolled students only
- **Parameters**: Course identifier, numerical rating (1-5), written feedback
- **Returns**: Success boolean
- **Constraints**: One evaluation per student per course

### Query Functions

#### `retrieve-course-information`
Fetches complete course details.
- **Parameters**: Course identifier
- **Returns**: Course information object

#### `verify-student-enrollment`
Checks if a student is enrolled in a specific course.
- **Parameters**: Course identifier, student address
- **Returns**: Enrollment status (boolean)

#### `fetch-student-evaluation`
Retrieves a specific student's evaluation for a course.
- **Parameters**: Course identifier, student address
- **Returns**: Evaluation data object

#### `compute-average-course-rating`
Calculates the weighted average rating for a course.
- **Parameters**: Course identifier
- **Returns**: Average rating (uint)

#### `generate-course-analytics`
Provides comprehensive analytics for a course.
- **Parameters**: Course identifier
- **Returns**: Analytics report object

## Security Features

### Access Control
- **Administrator Privileges**: Contract deployer has full system access
- **Instructor Rights**: Course-specific management capabilities
- **Student Permissions**: Can only submit evaluations for enrolled courses

### Data Validation
- Input length validation for all text fields
- Rating range verification (1-5 scale)
- Course identifier format checking
- Enrollment status verification

### Integrity Protection
- Prevents duplicate evaluation submissions
- Immutable evaluation records on blockchain
- Transparent rating aggregation
- Tamper-proof course management

## Usage Examples

### Creating a Course
```clarity
(initialize-academic-course "Introduction to Blockchain Development")
```

### Enrolling Students
```clarity
(register-student-enrollment u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Submitting Evaluation
```clarity
(process-course-evaluation u1 u5 u"Excellent course with practical examples and clear explanations.")
```

### Checking Course Analytics
```clarity
(generate-course-analytics u1)
```

## Deployment Requirements

- Stacks blockchain network
- Clarity smart contract runtime
- Administrative wallet for deployment
- Gas fees for contract deployment and transactions

## Best Practices

1. **Course Management**: Assign instructors before enrolling students
2. **Enrollment Timing**: Enroll students before enabling evaluations
3. **Evaluation Periods**: Use evaluation acceptance controls to manage submission windows
4. **Data Privacy**: Written feedback is stored on-chain; consider privacy implications
5. **Access Control**: Regularly review instructor assignments and administrative access

## Limitations

- Evaluations are immutable once submitted
- No built-in mechanism for evaluation updates or deletions
- Written feedback character limit of 500 characters
- Rating system fixed at 1-5 scale
- Course titles limited to ASCII characters only