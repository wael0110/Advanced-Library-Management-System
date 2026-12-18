CREATE TABLE BookTypes (
    TypeID        NUMBER PRIMARY KEY,
    TypeName      VARCHAR2(50) NOT NULL UNIQUE,
    DailyLateFee  NUMBER(6,2)  NOT NULL CHECK (DailyLateFee >= 0)
);

CREATE TABLE Books (
    BookID           NUMBER PRIMARY KEY,
    Title            VARCHAR2(150) NOT NULL,
    Author           VARCHAR2(100) NOT NULL,
    TypeID           NUMBER NOT NULL REFERENCES BookTypes(TypeID),
    TotalCopies      NUMBER(4) DEFAULT 1 NOT NULL,
    AvailableCopies  NUMBER(4) DEFAULT 1 NOT NULL,
    CONSTRAINT chk_copies CHECK (AvailableCopies <= TotalCopies)
);

GRANT INSERT, SELECT ON BookTypes TO C##User2;
GRANT INSERT, SELECT ON Books     TO C##User2;