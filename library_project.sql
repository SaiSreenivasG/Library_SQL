CREATE DATABASE LIBRARY;
USE LIBRARY;


CREATE TABLE tbl_publisher (
    publisher_PublisherName VARCHAR(255) PRIMARY KEY,
    publisher_PublisherAddress TEXT,
    publisher_PublisherPhone VARCHAR(15)
);

SELECT * FROM tbl_publisher;



CREATE TABLE tbl_book (
    book_BookID INT PRIMARY KEY,
    book_Title VARCHAR(255),
    book_PublisherName VARCHAR(255),
    FOREIGN KEY (book_PublisherName) REFERENCES tbl_publisher(publisher_PublisherName)
);

SELECT * FROM tbl_book;


CREATE TABLE tbl_book_authors (
    book_authors_AuthorID INT PRIMARY KEY AUTO_INCREMENT,
    book_authors_BookID INT,
    book_authors_AuthorName VARCHAR(255),
     FOREIGN KEY (book_authors_BookID) REFERENCES tbl_book(book_BookID)
);

SELECT * FROM tbl_book_authors;

CREATE TABLE tbl_library_branch (
    library_branch_BranchID INT PRIMARY KEY AUTO_INCREMENT,
    library_branch_BranchName VARCHAR(255),
    library_branch_BranchAddress TEXT
);
SELECT * FROM tbl_library_branch;

CREATE TABLE tbl_book_copies (
    book_copies_CopiesID INT PRIMARY KEY AUTO_INCREMENT,
    book_copies_BookID INT,
    book_copies_BranchID INT,
    book_copies_No_Of_Copies INT,
    FOREIGN KEY (book_copies_BookID) REFERENCES tbl_book(book_BookID),
    FOREIGN KEY (book_copies_BranchID) REFERENCES tbl_library_branch(library_branch_BranchID)
);
SELECT * FROM tbl_book_copies;

CREATE TABLE tbl_borrower (
    borrower_CardNo INT PRIMARY KEY,
    borrower_BorrowerName VARCHAR(255),
    borrower_BorrowerAddress TEXT,
    borrower_BorrowerPhone VARCHAR(15)
);

SELECT * FROM tbl_borrower;

CREATE TABLE tbl_book_loans (
    book_loans_LoansID INT PRIMARY KEY AUTO_INCREMENT,
    book_loans_BookID INT,
    book_loans_BranchID INT,
    book_loans_CardNo INT,
    book_loans_DateOut DATE,
    book_loans_DueDate DATE,
    FOREIGN KEY (book_loans_BookID) REFERENCES tbl_book(book_BookID),
    FOREIGN KEY (book_loans_BranchID) REFERENCES tbl_library_branch(library_branch_BranchID),
    FOREIGN KEY (book_loans_CardNo) REFERENCES tbl_borrower(borrower_CardNo)
);
SELECT * FROM tbl_book_loans;
SELECT * FROM tbl_publisher;
SELECT * FROM tbl_borrower;
SELECT * FROM tbl_library_branch;
SELECT * FROM tbl_book;
SELECT * FROM tbl_book_authors;
SELECT * FROM tbl_book_copies;

-- 1)How many copies of the book titled "The Lost Tribe" are owned by the library branch whose name is "Sharpstown"?
SELECT B.BOOK_TITLE, LB.LIBRARY_BRANCH_BRANCHNAME, BC.book_copies_No_Of_Copies
FROM tbl_book B 
JOIN tbl_book_copies BC
ON B.book_BookID = BC.book_copies_BookID
JOIN tbl_library_branch LB
ON BC.book_copies_BranchID = LB.library_branch_BranchID
WHERE B.book_Title = "The Lost Tribe"
AND LB.LIBRARY_BRANCH_BRANCHNAME = "Sharpstown";

-- 2)How many copies of the book titled "The Lost Tribe" are owned by each library branch?
SELECT B.BOOK_TITLE, LB.LIBRARY_BRANCH_BRANCHNAME, BC.book_copies_No_Of_Copies
FROM tbl_book B 
JOIN tbl_book_copies BC
ON B.book_BookID = BC.book_copies_BookID
JOIN tbl_library_branch LB
ON BC.book_copies_BranchID = LB.library_branch_BranchID
WHERE B.book_Title = "The Lost Tribe";

-- 3)Retrieve the names of all borrowers who do not have any books checked out.
SELECT TB.borrower_BorrowerName
FROM tbl_borrower TB LEFT JOIN
tbl_book_loans TBL 
ON TB.borrower_CardNo = TBL.book_loans_CardNo
WHERE TBL.book_loans_CardNo IS NULL;

-- 4)For each book that is loaned out from the "Sharpstown" branch and whose DueDate is 2/3/18, retrieve the book title, the borrower's name, and the borrower's address. 
SELECT B.BOOK_TITLE, TB.borrower_BorrowerName, TB.borrower_BorrowerAddress
FROM tbl_book B JOIN tbl_book_loans BL
ON B.book_BookID = BL.book_loans_BookID
JOIN tbl_library_branch TLB
ON BL.book_loans_BranchID = TLB.library_branch_BranchID
JOIN tbl_borrower TB
ON TB.borrower_CardNo = BL.book_loans_CardNo
WHERE TLB.library_branch_BranchName = "Sharpstown"
AND BL.book_loans_DueDate = '0002-03-18';

-- 5)For each library branch, retrieve the branch name and the total number of books loaned out from that branch
SELECT TLB.LIBRARY_BRANCH_BRANCHNAME, COUNT(*) AS TOTAL_BOOKS_LOANED
FROM tbl_library_branch TLB JOIN
tbl_book_loans TBL
ON TLB.library_branch_BranchID = TBL.book_loans_BranchID
GROUP BY TLB.library_branch_BranchName;

-- 6) Retrieve the names, addresses, and number of books checked out for all borrowers who have more than five books checked out.
SELECT
    b.borrower_BorrowerName,
    b.borrower_BorrowerAddress,
    COUNT(bl.book_loans_BookID) AS Number_Of_Books_Checked_Out
FROM tbl_borrower b
INNER JOIN tbl_book_loans bl
    ON b.borrower_CardNo = bl.book_loans_CardNo
GROUP BY
    b.borrower_CardNo,
    b.borrower_BorrowerName,
    b.borrower_BorrowerAddress
HAVING COUNT(bl.book_loans_BookID) > 5;


-- 7)For each book authored by "Stephen King", retrieve the title and the number of copies owned by the library branch whose name is "Central".
SELECT TB.book_Title, TBC.book_copies_No_Of_Copies FROM
tbl_book TB JOIN tbl_book_copies TBC
ON TB.book_BookID = TBC.book_copies_BookID
JOIN tbl_library_branch TLB
ON TBC.book_copies_BranchID = TLB.library_branch_BranchID
JOIN tbl_book_authors TBA
ON TB.book_BookID = TBA.book_authors_BookID
WHERE TBA.book_authors_AuthorName = "Stephen King"
AND TLB.library_branch_BranchName = "Central";


