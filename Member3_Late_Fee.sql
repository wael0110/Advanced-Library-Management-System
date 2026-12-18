SHOW USER

CREATE TABLE Students (
    StudentID NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    StudentName VARCHAR2(100) NOT NULL,
    MembershipStatus VARCHAR2(10) DEFAULT 'Active' NOT NULL
        CHECK (MembershipStatus IN ('Active','Suspended'))
);
CREATE TABLE BorrowingRecords (
    RecordID NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    StudentID NUMBER NOT NULL REFERENCES Students(StudentID),
    BookID NUMBER NOT NULL REFERENCES Books(BookID),
    BorrowDate DATE DEFAULT SYSDATE NOT NULL,
    ReturnDate DATE,
    Status VARCHAR2(10) DEFAULT 'Borrowed' NOT NULL
        CHECK (Status IN ('Borrowed','Returned'))
);

CREATE TABLE NotificationLogs (
    NotificationID NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    StudentID NUMBER NOT NULL REFERENCES Students(StudentID),
    BookID NUMBER NOT NULL REFERENCES Books(BookID),
    OverdueDays NUMBER NOT NULL,
    NotificationDate DATE DEFAULT SYSDATE
);

SELECT OBJECT_NAME, OBJECT_TYPE, STATUS
FROM USER_OBJECTS
WHERE OBJECT_NAME IN (
    'STUDENTS',
    'BORROWINGRECORDS',
    'NOTIFICATIONLOGS'
)
ORDER BY OBJECT_NAME;

DESC BORROWINGRECORDS;
DESC BOOKS;
DESC BOOKTYPES;
SELECT * FROM BOOKTYPES;
SELECT BOOKID, TITLE, TYPEID
FROM BOOKS;
CREATE TABLE Penalties (
    PenaltyID NUMBER PRIMARY KEY,
        RecordID NUMBER NOT NULL UNIQUE,
            Amount NUMBER(8,2) NOT NULL,
            PaymentStatus VARCHAR2(10) DEFAULT 'Unpaid' NOT NULL,
                CONSTRAINT fk_penalty_record
    FOREIGN KEY (RecordID)
    REFERENCES BorrowingRecords(RecordID)
);
DESC PENALTIES;

CREATE OR REPLACE FUNCTION Calculate_Late_Fee
(
    p_borrow_record_id IN NUMBER
)
RETURN NUMBER
IS
    v_borrow_date DATE;
    v_return_date DATE;
    v_daily_fee NUMBER(6,2);
    v_late_days NUMBER;
    v_total_fee NUMBER(8,2);
    v_penalty_count NUMBER;

BEGIN
    SELECT
        br.BorrowDate,
        br.ReturnDate,
        bt.DailyLateFee
    INTO
        v_borrow_date,
        v_return_date,
        v_daily_fee
    FROM BorrowingRecords br
    JOIN Books b
        ON br.BookID = b.BookID
    JOIN BookTypes bt
        ON b.TypeID = bt.TypeID
    WHERE br.RecordID = p_borrow_record_id;

    IF v_return_date IS NULL THEN
        v_late_days := TRUNC(SYSDATE) - TRUNC(v_borrow_date) - 7;
    ELSE
        v_late_days := TRUNC(v_return_date) - TRUNC(v_borrow_date) - 7;
    END IF;

    IF v_late_days < 0 THEN
        v_late_days := 0;
    END IF;

    v_total_fee := v_late_days * v_daily_fee;

    SELECT COUNT(*)
    INTO v_penalty_count
    FROM Penalties
    WHERE RecordID = p_borrow_record_id;
        IF v_penalty_count > 0 THEN

        UPDATE Penalties
        SET Amount = v_total_fee
        WHERE RecordID = p_borrow_record_id;

    ELSE

        INSERT INTO Penalties
        (
            PenaltyID,
            RecordID,
            Amount,
            PaymentStatus
        )
        VALUES
        (
            PENALTY_SEQ.NEXTVAL,
            p_borrow_record_id,
            v_total_fee,
            'Unpaid'
        );

    END IF;

    RETURN v_total_fee;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;

    WHEN OTHERS THEN
        RAISE;

END;
/
SELECT COUNT(*) AS Penalty_Count
FROM Penalties
WHERE RecordID = 1;