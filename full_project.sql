
-- Full SQL Schema for Booking.com Project

-- Payment Table
CREATE TABLE Payment(
 PaymentID INT PRIMARY KEY,
 Method VARCHAR(20) NOT NULL,
 PaymentAmount NUMERIC(7,2) NOT NULL,
 CardNumber VARCHAR(19) NOT NULL,
 NameOnCard VARCHAR(45) NOT NULL,
 CardExpiryDate VARCHAR(5) NOT NULL,
 CONSTRAINT CK_Payment_Amount_Positive CHECK (PaymentAmount >= 0)
);

-- User Table
CREATE TABLE [user](
 UserID INT PRIMARY KEY,
 FirstName VARCHAR(35) NOT NULL,
 LastName VARCHAR(35) NOT NULL,
 Email VARCHAR(50) NOT NULL UNIQUE,
 PhoneNumber VARCHAR(12) NOT NULL,
 LoyaltyNumber VARCHAR(40) NULL,
 Password VARCHAR(50) NOT NULL
);

-- PostalCodeInfo Table
CREATE TABLE PostalCodeInfo (
 PostalCode VARCHAR(7) PRIMARY KEY,
 City VARCHAR(45) NOT NULL,
 Province VARCHAR(35) NOT NULL,
 Country VARCHAR(45) NOT NULL
);

-- Property Table
CREATE TABLE Property (
 PropertyID INT PRIMARY KEY,
 PropertyName VARCHAR(100) NOT NULL,
 Street VARCHAR(40) NOT NULL,
 PostalCode VARCHAR(7) NOT NULL,
 PropertyType VARCHAR(50) NOT NULL,
 StarRating INT,
 MealOptions VARCHAR(200),
 CancellationPolicy VARCHAR(500) NOT NULL,
 CONSTRAINT CK_StarRating_Range CHECK (StarRating BETWEEN 1 AND 5),
 FOREIGN KEY (PostalCode) REFERENCES PostalCodeInfo(PostalCode)
 ON UPDATE CASCADE
 ON DELETE NO ACTION
);

-- Amenities Table
CREATE TABLE Amenities (
 AmenityID INT PRIMARY KEY,
 AmenityName VARCHAR(100) NOT NULL
);

-- Booking Table
CREATE TABLE Booking(
 BookingID INT PRIMARY KEY,
 CheckInDate DATE NOT NULL,
 CheckOutDate DATE NOT NULL,
 BookingDate DATE NOT NULL,
 StatusBook VARCHAR(20) NOT NULL,
 UserID INT NOT NULL,
 PaymentID INT NOT NULL,
 FOREIGN KEY (UserID) REFERENCES [user](UserID)
 ON UPDATE CASCADE
 ON DELETE NO ACTION,
 FOREIGN KEY (PaymentID) REFERENCES Payment(PaymentID)
 ON UPDATE NO ACTION
 ON DELETE NO ACTION
);

-- Review Table
CREATE TABLE Review(
 ReviewID INT PRIMARY KEY,
 Rating INT NOT NULL,
 ReviewText VARCHAR(500),
 ReviewDate DATE NOT NULL,
 UserID INT NOT NULL,
 PropertyID INT NOT NULL,
 CONSTRAINT CK_Review_RatingRange CHECK (Rating BETWEEN 1 AND 10),
 FOREIGN KEY (UserID) REFERENCES [user](UserID)
 ON UPDATE CASCADE
 ON DELETE NO ACTION,
 FOREIGN KEY (PropertyID) REFERENCES Property(PropertyID)
 ON UPDATE NO ACTION
 ON DELETE NO ACTION
);

-- Room Table
CREATE TABLE Room (
 RoomID INT PRIMARY KEY,
 RoomType VARCHAR(45) NOT NULL,
 Description VARCHAR(500) NOT NULL,
 MaxOccupancy INT NOT NULL,
 PricePerNight NUMERIC(7,2) NOT NULL,
 BedType VARCHAR(45) NOT NULL,
 Availability VARCHAR(20) NOT NULL,
 PropertyID INT NOT NULL,
 CONSTRAINT CK_Room_MaxOccupancy_Positive CHECK (MaxOccupancy > 0),
 CONSTRAINT CK_Room_Price_Positive CHECK (PricePerNight >= 0),
 FOREIGN KEY (PropertyID) REFERENCES Property(PropertyID)
 ON UPDATE CASCADE
 ON DELETE NO ACTION
);

-- BookedRooms Table
CREATE TABLE BookedRooms (
 BookingID INT NOT NULL,
 RoomID INT NOT NULL,
 PRIMARY KEY (BookingID, RoomID),
 FOREIGN KEY (BookingID) REFERENCES Booking(BookingID)
 ON UPDATE CASCADE
 ON DELETE NO ACTION,
 FOREIGN KEY (RoomID) REFERENCES Room(RoomID)
 ON UPDATE NO ACTION
 ON DELETE NO ACTION
);

-- RoomAmenities Table
CREATE TABLE RoomAmenities (
 RoomID INT NOT NULL,
 AmenityID INT NOT NULL,
 PRIMARY KEY (RoomID, AmenityID),
 FOREIGN KEY (RoomID) REFERENCES Room(RoomID)
 ON UPDATE CASCADE
 ON DELETE NO ACTION,
 FOREIGN KEY (AmenityID) REFERENCES Amenities(AmenityID)
 ON UPDATE NO ACTION
 ON DELETE NO ACTION
);

-- Facilities Table
CREATE TABLE Facilities (
 FacilityID INT PRIMARY KEY,
 FacilityName VARCHAR(100) NOT NULL
);

-- PropertyFacilities Table
CREATE TABLE PropertyFacilities (
 PropertyID INT NOT NULL,
 FacilityID INT NOT NULL,
 PRIMARY KEY (PropertyID, FacilityID),
 FOREIGN KEY (PropertyID) REFERENCES Property(PropertyID)
 ON UPDATE CASCADE
 ON DELETE NO ACTION,
 FOREIGN KEY (FacilityID) REFERENCES Facilities(FacilityID)
 ON UPDATE NO ACTION
 ON DELETE NO ACTION
);

-- Sample SQL Queries
-- 1. Average Review Rating
SELECT P.PropertyName, AVG(R.Rating) AS AvgRating
FROM Property P
JOIN Review R ON P.PropertyID = R.PropertyID
GROUP BY P.PropertyName
ORDER BY AvgRating DESC;

-- 2. Properties Ranked by Avg Room Price
SELECT P.PropertyName, AVG(R.PricePerNight) AS AvgRoomPrice
FROM Property P
JOIN Room R ON P.PropertyID = R.PropertyID
GROUP BY P.PropertyName
ORDER BY AvgRoomPrice DESC;

-- 3. Properties with Swimming Pool AND Restaurant
SELECT DISTINCT P.PropertyName
FROM Property P
JOIN PropertyFacilities PF1 ON P.PropertyID = PF1.PropertyID
JOIN PropertyFacilities PF2 ON P.PropertyID = PF2.PropertyID
WHERE PF1.FacilityID = 2 AND PF2.FacilityID = 5;

-- 4. Properties with Rating >= 8
SELECT P.PropertyName, AVG(R.Rating) AS AvgRating
FROM Property P
JOIN Review R ON P.PropertyID = R.PropertyID
GROUP BY P.PropertyName
HAVING AVG(R.Rating) >= 8
ORDER BY AvgRating DESC;

-- 5. Revenue Per Property
SELECT P.PropertyName,
       SUM(BR.TotalPrice) AS TotalRevenue
FROM Property P
JOIN Room R ON P.PropertyID = R.PropertyID
JOIN BookedRooms BR ON R.RoomID = BR.RoomID
JOIN Booking B ON BR.BookingID = B.BookingID
GROUP BY P.PropertyName
ORDER BY TotalRevenue DESC;
