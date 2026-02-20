
-- Cleaning Data in SQL Queries

-- Updating Empty Values into NULL Values
UPDATE NashvilleHousing SET PropertyAddress = NULL WHERE PropertyAddress = '';

SELECT * 
FROM covid_cases.NashvilleHousing;

-- Standardize Date Format

SELECT SaleDate, STR_TO_DATE(SaleDate,'%M %e, %Y')
FROM covid_cases.NashvilleHousing;

UPDATE NashvilleHousing
SET SaleDate = STR_TO_DATE(SaleDate,'%M %e, %Y');

ALTER TABLE NashvilleHousing
MODIFY COLUMN SaleDate DATE;

-- Populate Property Address Data

SELECT *
FROM covid_cases.NashvilleHousing
-- WHERE PropertyAddress is NULL
ORDER BY ParcelID
;

SELECT a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, IFNULL(a.PropertyAddress, b.PropertyAddress)
FROM covid_cases.NashvilleHousing a
JOIN covid_cases.NashvilleHousing b
	ON a.ParcelID = b.ParcelID
    AND a.`UniqueID` <> b.`UniqueID`
WHERE a.PropertyAddress IS NULL
;


UPDATE covid_cases.NashvilleHousing a
JOIN covid_cases.NashvilleHousing b
    ON a.ParcelID = b.ParcelID
   AND a.UniqueID <> b.UniqueID
SET a.PropertyAddress = IFNULL(a.PropertyAddress, b.PropertyAddress)
WHERE a.PropertyAddress IS NULL;

-- Breaking out Address Into Individual Columns (Address, City, State)

SELECT PropertyAddress
FROM covid_cases.NashvilleHousing
-- WHERE PropertyAddress is NULL
-- ORDER BY ParcelID
;


SELECT 
SUBSTRING(PropertyAddress, 1, LOCATE(',', PropertyAddress) - 1) AS Address
, SUBSTRING(PropertyAddress, LOCATE(',', PropertyAddress) + 1, LENGTH(PropertyAddress)) AS Address
FROM covid_cases.NashvilleHousing;


ALTER TABLE NashvilleHousing
ADD PropertySplitAddress VARCHAR(255);

UPDATE NashvilleHousing
SET PropertySplitAddress = SUBSTRING(PropertyAddress, 1, LOCATE(',', PropertyAddress) - 1);

ALTER TABLE NashvilleHousing
ADD PropertySplitCity VARCHAR(255);

UPDATE NashvilleHousing
SET PropertySplitCity = SUBSTRING(PropertyAddress, LOCATE(',', PropertyAddress) + 1, LENGTH(PropertyAddress));


SELECT *
FROM covid_cases.NashvilleHousing;


SELECT OwnerAddress
FROM covid_cases.NashvilleHousing;

SELECT
SUBSTRING_INDEX(OwnerAddress,',', 1)
,SUBSTRING_INDEX(SUBSTRING_INDEX(OwnerAddress, ',', 2), ',', -1)
,SUBSTRING_INDEX(OwnerAddress, ',', -1)
FROM covid_cases.NashvilleHousing;

ALTER TABLE NashvilleHousing
ADD OwnerSplitAddress VARCHAR(255);

UPDATE NashvilleHousing
SET OwnerSplitAddress = SUBSTRING_INDEX(OwnerAddress,',', 1);

ALTER TABLE NashvilleHousing
ADD OwnerSplitCity VARCHAR(255);

UPDATE NashvilleHousing
SET OwnerSplitCity = SUBSTRING_INDEX(SUBSTRING_INDEX(OwnerAddress, ',', 2), ',', -1);

ALTER TABLE NashvilleHousing
ADD OwnerSplitState VARCHAR(255);

UPDATE NashvilleHousing
SET OwnerSplitState = SUBSTRING_INDEX(OwnerAddress, ',', -1);

SELECT *
FROM covid_cases.NashvilleHousing;

-- Change Y and N to Yes and No in "Sold as Vacant" field
SELECT DISTINCT(SoldAsVacant), COUNT(SoldAsVacant)
FROM covid_cases.NashvilleHousing
GROUP BY SoldAsVacant
ORDER BY 2;


SELECT SoldAsVacant
, CASE WHEN SoldAsVacant = 'Y' THEN 'Yes'
		WHEN SoldAsVacant = 'N' THEN 'No'
        ELSE SoldAsVacant
        END
FROM covid_cases.NashvilleHousing;

UPDATE NashvilleHousing
SET SoldAsVacant = CASE WHEN SoldAsVacant = 'Y' THEN 'Yes'
		WHEN SoldAsVacant = 'N' THEN 'No'
        ELSE SoldAsVacant
        END;
        
-- Remove Duplicates

WITH RowNumCTE AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY ParcelID,
                            PropertyAddress,
                            SalePrice,
                            SaleDate,
                            LegalReference
               ORDER BY UniqueID
           ) AS row_num
    FROM covid_cases.NashvilleHousing
)
SELECT *
FROM RowNumCTE
WHERE row_num > 1;

WITH RowNumCTE AS (
    SELECT UniqueID,
           ROW_NUMBER() OVER (
               PARTITION BY ParcelID,
                            PropertyAddress,
                            SalePrice,
                            SaleDate,
                            LegalReference
               ORDER BY UniqueID
           ) AS row_num
    FROM covid_cases.NashvilleHousing
)
DELETE nh
FROM covid_cases.NashvilleHousing nh
JOIN RowNumCTE r
    ON nh.UniqueID = r.UniqueID
WHERE r.row_num > 1;


-- Delete Unused Columns
SELECT *
FROM covid_cases.NashvilleHousing;

ALTER TABLE covid_cases.NashvilleHousing
DROP COLUMN OwnerAddress, 
DROP COLUMN TaxDistrict, 
DROP COLUMN PropertyAddress;