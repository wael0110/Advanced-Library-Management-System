-- =====================================================================
-- Member 2 - Task 2: Overdue Notifications
-- Run as C##User1 (the schema that owns Books and BookTypes), in this order.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 0. PRIVILEGE (run ONCE as C##Manager / SYSTEM, NOT as C##User1)
-- ---------------------------------------------------------------------
-- GRANT CREATE PROCEDURE TO C##User1;
-- GRANT CREATE TRIGGER, CREATE SEQUENCE TO C##User1;   -- needed by later members

-- ---------------------------------------------------------------------
-- 1. SUPPORTING TABLES (skip any that a teammate has already created)
-- ---------------------------------------------------------------------
CREATE TABLE Students (
    StudentID         NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    StudentName       VARCHAR2(100) NOT NULL,
    MembershipStatus  VARCHAR2(10) DEFAULT 'Active' NOT NULL
        CHECK (MembershipStatus IN ('Active','Suspended'))
);

CREATE TABLE BorrowingRecords (
    RecordID    NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    StudentID   NUMBER NOT NULL REFERENCES Students(StudentID),
    BookID      NUMBER NOT NULL REFERENCES Books(BookID),
    BorrowDate  DATE DEFAULT SYSDATE NOT NULL,
    ReturnDate  DATE,                                   -- NULL = not returned yet
    Status      VARCHAR2(10) DEFAULT 'Borrowed' NOT NULL
        CHECK (Status IN ('Borrowed','Returned'))
);

-- ---------------------------------------------------------------------
-- 2. NotificationLogs TABLE
--    One row per overdue notification. No UNIQUE constraint on purpose:
--    running the procedure again may notify the same overdue book again.
-- ---------------------------------------------------------------------
CREATE TABLE NotificationLogs (
    NotificationID    NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    StudentID         NUMBER NOT NULL REFERENCES Students(StudentID),
    BookID            NUMBER NOT NULL REFERENCES Books(BookID),
    OverdueDays       NUMBER NOT NULL,
    NotificationDate  DATE DEFAULT SYSDATE NOT NULL
);

-- ---------------------------------------------------------------------
-- 3. PROCEDURE Notify_Overdue_Books
--    Finds records NOT returned whose borrowing period exceeded 7 days,
--    computes overdue days from the end of the 7-day period up to today,
--    and logs one notification per overdue record.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE Notify_Overdue_Books IS
    -- Explicit cursor: unreturned books borrowed more than 7 days ago
    CURSOR c_overdue IS
        SELECT StudentID, BookID, BorrowDate
        FROM   BorrowingRecords
        WHERE  ReturnDate IS NULL
        AND    TRUNC(SYSDATE) - TRUNC(BorrowDate) > 7;

    v_overdue_days NUMBER;
    v_count        NUMBER := 0;
BEGIN
    FOR r IN c_overdue LOOP
        -- Overdue days = today - (BorrowDate + 7)
        v_overdue_days := TRUNC(SYSDATE) - (TRUNC(r.BorrowDate) + 7);

        INSERT INTO NotificationLogs (StudentID, BookID, OverdueDays, NotificationDate)
        VALUES (r.StudentID, r.BookID, v_overdue_days, SYSDATE);

        v_count := v_count + 1;
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE(v_count || ' overdue notification(s) created.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
        RAISE;
END Notify_Overdue_Books;
/

-- ---------------------------------------------------------------------
-- 4. SAMPLE DATA (dates are relative to today, so the test always works)
--    Note: Member 4's validation trigger may block some of these inserts.
-- ---------------------------------------------------------------------
INSERT INTO Students (StudentName) VALUES ('Ali Hassan');
INSERT INTO Students (StudentName) VALUES ('Sara Ahmed');
INSERT INTO Students (StudentName) VALUES ('Omar Khaled');

INSERT INTO BorrowingRecords (StudentID, BookID, BorrowDate, ReturnDate, Status)
VALUES (1, 1, SYSDATE-12, NULL, 'Borrowed');            -- overdue 5 days
INSERT INTO BorrowingRecords (StudentID, BookID, BorrowDate, ReturnDate, Status)
VALUES (2, 2, SYSDATE-30, NULL, 'Borrowed');            -- overdue 23 days
INSERT INTO BorrowingRecords (StudentID, BookID, BorrowDate, ReturnDate, Status)
VALUES (1, 3, SYSDATE-7,  NULL, 'Borrowed');            -- exactly 7 days: NOT overdue
INSERT INTO BorrowingRecords (StudentID, BookID, BorrowDate, ReturnDate, Status)
VALUES (3, 4, SYSDATE-3,  NULL, 'Borrowed');            -- within period: NOT overdue
INSERT INTO BorrowingRecords (StudentID, BookID, BorrowDate, ReturnDate, Status)
VALUES (3, 5, SYSDATE-20, SYSDATE-5, 'Returned');       -- returned: NOT notified
COMMIT;

-- ---------------------------------------------------------------------
-- 5. TEST (expected: 2 rows - student 1/book 1/5 days, student 2/book 2/23 days;
--    run twice to show that a second run adds 2 more rows)
-- ---------------------------------------------------------------------
SET SERVEROUTPUT ON
EXEC Notify_Overdue_Books;
SELECT * FROM NotificationLogs ORDER BY NotificationID;
