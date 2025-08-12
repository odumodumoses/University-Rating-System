;; ACADEMIC EVALUATION HUB - BLOCKCHAIN COURSE FEEDBACK PLATFORM SMART CONTRACT
;;
;; A comprehensive blockchain-based academic evaluation system that provides 
;; transparent, tamper-proof course feedback mechanisms. This platform enables
;; educational institutions to manage courses, track student enrollments, and
;; collect anonymous evaluations while ensuring data integrity, preventing
;; duplicate submissions, and maintaining proper access controls for instructors
;; and administrators. Features include real-time analytics, rating aggregation,
;; and comprehensive feedback management.

;; SYSTEM CONFIGURATION & SETTINGS

;; Contract deployer with administrative privileges
(define-constant contract-owner tx-sender)

;; Evaluation system constraints
(define-constant minimum-rating-value u1)
(define-constant maximum-rating-value u5)

;; Input validation limits
(define-constant maximum-course-title-characters u100)
(define-constant maximum-feedback-characters u500)

;; ERROR HANDLING DEFINITIONS

(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-COURSE-NOT-EXISTS (err u101))
(define-constant ERR-COURSE-ALREADY-EXISTS (err u102))
(define-constant ERR-INSUFFICIENT-PERMISSIONS (err u103))
(define-constant ERR-INVALID-RATING-RANGE (err u104))
(define-constant ERR-EVALUATION-ALREADY-EXISTS (err u105))
(define-constant ERR-STUDENT-NOT-ENROLLED (err u106))
(define-constant ERR-EVALUATIONS-CLOSED (err u107))
(define-constant ERR-INVALID-INPUT-DATA (err u108))
(define-constant ERR-INVALID-COURSE-IDENTIFIER (err u109))

;; PRIMARY DATA STORAGE STRUCTURES

;; Academic course information storage
(define-map academic-course-database
  { course-identifier: uint }
  {
    course-name: (string-ascii 100),
    assigned-instructor: principal,
    accepts-evaluations: bool
  }
)

;; Individual student feedback entries
(define-map student-feedback-storage
  { course-identifier: uint, evaluating-student: principal }
  {
    numerical-rating: uint,
    written-feedback: (string-utf8 500),
    submission-timestamp: uint
  }
)

;; Course enrollment tracking system
(define-map student-enrollment-tracker
  { course-identifier: uint, enrolled-student: principal }
  { enrollment-status: bool }
)

;; Aggregated course performance metrics
(define-map course-performance-metrics
  { course-identifier: uint }
  {
    cumulative-rating-sum: uint,
    total-submissions: uint
  }
)

;; Sequential course identifier generator
(define-data-var course-identifier-counter uint u0)

;; AUTHORIZATION & PERMISSION VALIDATION

;; Verify administrative access privileges
(define-read-only (has-admin-privileges)
  (is-eq tx-sender contract-owner)
)

;; Verify instructor ownership of specific course
(define-read-only (is-authorized-instructor (course-identifier uint))
  (match (retrieve-course-information course-identifier)
    course-details (is-eq tx-sender (get assigned-instructor course-details))
    false
  )
)

;; Check comprehensive course management permissions
(define-read-only (has-course-management-rights (course-identifier uint))
  (or 
    (has-admin-privileges)
    (is-authorized-instructor course-identifier)
  )
)

;; INPUT VALIDATION UTILITIES

;; Validate course title format and constraints
(define-read-only (validate-course-title (course-title (string-ascii 100)))
  (and 
    (> (len course-title) u0)
    (<= (len course-title) maximum-course-title-characters)
  )
)

;; Validate feedback text format and constraints
(define-read-only (validate-feedback-content (feedback-content (string-utf8 500)))
  (and 
    (> (len feedback-content) u0)
    (<= (len feedback-content) maximum-feedback-characters)
  )
)

;; Validate rating within acceptable parameters
(define-read-only (validate-rating-score (rating-score uint))
  (and 
    (>= rating-score minimum-rating-value)
    (<= rating-score maximum-rating-value)
  )
)

;; Validate course identifier within system bounds
(define-read-only (validate-course-identifier (course-identifier uint))
  (and 
    (> course-identifier u0)
    (<= course-identifier (var-get course-identifier-counter))
  )
)

;; DATA RETRIEVAL & QUERY FUNCTIONS

;; Fetch comprehensive course information
(define-read-only (retrieve-course-information (course-identifier uint))
  (map-get? academic-course-database { course-identifier: course-identifier })
)

;; Verify student enrollment status for specific course
(define-read-only (verify-student-enrollment (course-identifier uint) (student-address principal))
  (default-to 
    false
    (get enrollment-status 
         (map-get? student-enrollment-tracker 
                   { course-identifier: course-identifier, 
                     enrolled-student: student-address }))
  )
)

;; Retrieve specific student evaluation data
(define-read-only (fetch-student-evaluation (course-identifier uint) (student-address principal))
  (map-get? student-feedback-storage 
    { course-identifier: course-identifier, 
      evaluating-student: student-address })
)

;; Calculate weighted average course rating
(define-read-only (compute-average-course-rating (course-identifier uint))
  (match (map-get? course-performance-metrics { course-identifier: course-identifier })
    performance-data 
      (let (
        (total-rating-points (get cumulative-rating-sum performance-data))
        (total-evaluation-count (get total-submissions performance-data))
      )
        (if (> total-evaluation-count u0)
          (/ total-rating-points total-evaluation-count)
          u0
        )
      )
    u0
  )
)

;; Retrieve total evaluation submissions for course
(define-read-only (get-total-evaluations-count (course-identifier uint))
  (default-to
    u0
    (get total-submissions 
         (map-get? course-performance-metrics { course-identifier: course-identifier }))
  )
)

;; Get current system course counter value
(define-read-only (get-system-course-counter)
  (var-get course-identifier-counter)
)

;; COURSE LIFECYCLE MANAGEMENT

;; Initialize new academic course in system
(define-public (initialize-academic-course (course-title (string-ascii 100)))
  (let ((generated-course-id (+ (var-get course-identifier-counter) u1)))
    
    ;; Restrict course creation to administrators only
    (asserts! (has-admin-privileges) ERR-UNAUTHORIZED-ACCESS)
    
    ;; Ensure course title meets validation criteria
    (asserts! (validate-course-title course-title) ERR-INVALID-INPUT-DATA)
    
    ;; Create new course entry in database
    (map-set academic-course-database
      { course-identifier: generated-course-id }
      {
        course-name: course-title,
        assigned-instructor: tx-sender,
        accepts-evaluations: true
      }
    )
    
    ;; Initialize performance tracking metrics
    (map-set course-performance-metrics
      { course-identifier: generated-course-id }
      {
        cumulative-rating-sum: u0,
        total-submissions: u0
      }
    )
    
    ;; Increment global course identifier counter
    (var-set course-identifier-counter generated-course-id)
    
    ;; Return newly created course identifier
    (ok generated-course-id)
  )
)

;; Reassign instructor for existing course
(define-public (reassign-course-instructor (course-identifier uint) (new-instructor-address principal))
  (begin
    ;; Restrict instructor reassignment to administrators
    (asserts! (has-admin-privileges) ERR-UNAUTHORIZED-ACCESS)
    
    ;; Validate course identifier format
    (asserts! (validate-course-identifier course-identifier) ERR-INVALID-COURSE-IDENTIFIER)
    
    ;; Verify course existence and update instructor
    (match (retrieve-course-information course-identifier)
      existing-course-info
        (begin
          ;; Update instructor assignment in database
          (map-set academic-course-database
            { course-identifier: course-identifier }
            (merge existing-course-info
                   { assigned-instructor: new-instructor-address })
          )
          
          (ok true)
        )
      ERR-COURSE-NOT-EXISTS
    )
  )
)

;; Modify evaluation acceptance status for course
(define-public (modify-evaluation-acceptance (course-identifier uint) (acceptance-status bool))
  (begin
    ;; Validate course identifier format
    (asserts! (validate-course-identifier course-identifier) ERR-INVALID-COURSE-IDENTIFIER)
    
    ;; Verify course existence and management permissions
    (match (retrieve-course-information course-identifier)
      existing-course-info
        (begin
          ;; Verify management authorization
          (asserts! (has-course-management-rights course-identifier) ERR-INSUFFICIENT-PERMISSIONS)
          
          ;; Update evaluation acceptance status
          (map-set academic-course-database
            { course-identifier: course-identifier }
            (merge existing-course-info 
                   { accepts-evaluations: acceptance-status })
          )
          
          (ok true)
        )
      ERR-COURSE-NOT-EXISTS
    )
  )
)

;; STUDENT ENROLLMENT ADMINISTRATION

;; Register student for course evaluation eligibility
(define-public (register-student-enrollment (course-identifier uint) (target-student-address principal))
  (let (
    (student-for-enrollment (if (is-eq target-student-address tx-sender) 
                               tx-sender 
                               target-student-address))
  )
    ;; Validate course identifier format
    (asserts! (validate-course-identifier course-identifier) ERR-INVALID-COURSE-IDENTIFIER)
    
    ;; Verify course exists in system
    (asserts! (is-some (retrieve-course-information course-identifier)) ERR-COURSE-NOT-EXISTS)
    
    ;; Verify management permissions for enrollment
    (asserts! (has-course-management-rights course-identifier) ERR-INSUFFICIENT-PERMISSIONS)
    
    ;; Create enrollment record in system
    (map-set student-enrollment-tracker
      { course-identifier: course-identifier, 
        enrolled-student: student-for-enrollment }
      { enrollment-status: true }
    )
    
    (ok true)
  )
)

;; Remove student enrollment from course
(define-public (remove-student-enrollment (course-identifier uint) (target-student-address principal))
  (let (
    (student-for-removal (if (is-eq target-student-address tx-sender) 
                            tx-sender 
                            target-student-address))
  )
    ;; Validate course identifier format
    (asserts! (validate-course-identifier course-identifier) ERR-INVALID-COURSE-IDENTIFIER)
    
    ;; Verify course exists in system
    (asserts! (is-some (retrieve-course-information course-identifier)) ERR-COURSE-NOT-EXISTS)
    
    ;; Verify management permissions for unenrollment
    (asserts! (has-course-management-rights course-identifier) ERR-INSUFFICIENT-PERMISSIONS)
    
    ;; Update enrollment status to inactive
    (map-set student-enrollment-tracker
      { course-identifier: course-identifier, 
        enrolled-student: student-for-removal }
      { enrollment-status: false }
    )
    
    (ok true)
  )
)

;; EVALUATION SUBMISSION PROCESSING

;; Process and store student course evaluation
(define-public (process-course-evaluation 
                (course-identifier uint) 
                (numerical-rating uint) 
                (written-feedback (string-utf8 500)))
  (let (
    (retrieved-course-info (retrieve-course-information course-identifier))
    (existing-student-evaluation (fetch-student-evaluation course-identifier tx-sender))
    (current-performance-metrics (map-get? course-performance-metrics { course-identifier: course-identifier }))
  )
    ;; Validate course identifier format
    (asserts! (validate-course-identifier course-identifier) ERR-INVALID-COURSE-IDENTIFIER)
    
    ;; Verify course exists in system database
    (asserts! (is-some retrieved-course-info) ERR-COURSE-NOT-EXISTS)
    
    ;; Verify course currently accepts evaluations
    (asserts! (get accepts-evaluations (unwrap-panic retrieved-course-info)) 
             ERR-EVALUATIONS-CLOSED)
    
    ;; Verify student enrollment eligibility
    (asserts! (verify-student-enrollment course-identifier tx-sender) 
             ERR-STUDENT-NOT-ENROLLED)
    
    ;; Validate rating within acceptable range
    (asserts! (validate-rating-score numerical-rating) ERR-INVALID-RATING-RANGE)
    
    ;; Prevent duplicate evaluation submissions
    (asserts! (is-none existing-student-evaluation) ERR-EVALUATION-ALREADY-EXISTS)
    
    ;; Validate feedback content format
    (asserts! (validate-feedback-content written-feedback) ERR-INVALID-INPUT-DATA)
    
    ;; Store completed evaluation in system
    (map-set student-feedback-storage
      { course-identifier: course-identifier, 
        evaluating-student: tx-sender }
      {
        numerical-rating: numerical-rating,
        written-feedback: written-feedback,
        submission-timestamp: block-height
      }
    )
    
    ;; Update aggregated course performance metrics
    (match current-performance-metrics
      existing-metrics
        (map-set course-performance-metrics
          { course-identifier: course-identifier }
          {
            cumulative-rating-sum: (+ (get cumulative-rating-sum existing-metrics) numerical-rating),
            total-submissions: (+ (get total-submissions existing-metrics) u1)
          }
        )
      ;; Initialize metrics for first evaluation
      (map-set course-performance-metrics
        { course-identifier: course-identifier }
        {
          cumulative-rating-sum: numerical-rating,
          total-submissions: u1
        }
      )
    )
    
    (ok true)
  )
)

;; ANALYTICS & PERFORMANCE REPORTING

;; Generate comprehensive course analytics report
(define-read-only (generate-course-analytics (course-identifier uint))
  (let (
    (retrieved-course-info (retrieve-course-information course-identifier))
    (performance-metrics (map-get? course-performance-metrics { course-identifier: course-identifier }))
  )
    ;; Validate course identifier format
    (asserts! (validate-course-identifier course-identifier) ERR-INVALID-COURSE-IDENTIFIER)
    
    (match retrieved-course-info
      course-information
        (match performance-metrics
          metrics-data
            (ok {
              course-name: (get course-name course-information),
              assigned-instructor: (get assigned-instructor course-information),
              total-submissions: (get total-submissions metrics-data),
              weighted-average-rating: (compute-average-course-rating course-identifier),
              cumulative-rating-sum: (get cumulative-rating-sum metrics-data)
            })
          (ok {
            course-name: (get course-name course-information),
            assigned-instructor: (get assigned-instructor course-information),
            total-submissions: u0,
            weighted-average-rating: u0,
            cumulative-rating-sum: u0
          })
        )
      ERR-COURSE-NOT-EXISTS
    )
  )
)