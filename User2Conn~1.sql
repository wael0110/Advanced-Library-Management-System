INSERT INTO C##User1.BookTypes VALUES (1, 'Textbook',  5);
INSERT INTO C##User1.BookTypes VALUES (2, 'Novel',     2);
INSERT INTO C##User1.BookTypes VALUES (3, 'Reference', 10);
INSERT INTO C##User1.BookTypes VALUES (4, 'Science',   4);
INSERT INTO C##User1.BookTypes VALUES (5, 'History',   3);

INSERT INTO C##User1.Books VALUES (1, 'Database System Concepts', 'Silberschatz', 1, 3, 3);
INSERT INTO C##User1.Books VALUES (2, 'The Alchemist',             'Paulo Coelho', 2, 2, 2);
INSERT INTO C##User1.Books VALUES (3, 'Oracle PL/SQL Reference',   'Feuerstein',   3, 1, 1);
INSERT INTO C##User1.Books VALUES (4, 'A Brief History of Time',  'Hawking',      4, 2, 2);
INSERT INTO C##User1.Books VALUES (5, 'The Silk Roads',            'Frankopan',    5, 2, 2);
COMMIT;

SELECT b.BookID, b.Title, t.TypeName
  FROM C##User1.Books b JOIN C##User1.BookTypes t ON t.TypeID = b.TypeID;