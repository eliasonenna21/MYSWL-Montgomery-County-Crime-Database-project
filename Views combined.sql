#First View

USE mydb;
CREATE OR REPLACE VIEW School_Hours_Crimes AS
SELECT distinct
it.IncidentID,
ct.`Crime Name1` as Crime_Category,
ct.`Crime Name3` as Crime_Type,
it.Start_Date_Time as Crime_Start_Time
From `crime table` ct
JOIN `linking table` lt on ct.CrimeID = lt.`Crime ID`
JOIN `incidenttime table` it on it.IncidentID = lt.IncidentID
Where Date_format(it.Start_Date_Time, '%T')
Between '07:30:00' AND '17:00:00'
Order by it.IncidentID;


#Second View
USE mydb;

-- Query 2 (Sejal): Incidents by crime type
-- Shows which kinds of crime are reported most often near Silver Spring
-- schools, how many victims each type involved, and each type's share of all incidents.
CREATE OR REPLACE VIEW crime_type_summary AS
SELECT
    ct.`Crime Name1`                       AS Crime_Category,
    ct.`Crime Name2`                       AS Crime_Type,
    COUNT(ct.IncidentID)                   AS Total_Incidents,
    SUM(ct.Victims)                        AS Total_Victims,
    ROUND(COUNT(ct.IncidentID) * 100.0 /
          (SELECT COUNT(*) FROM `incident table`), 1) AS Pct_of_All_Incidents
FROM (
    -- One row per incident and crime type. The crime table repeats each
    -- offense three times, so DISTINCT stops incidents being counted 3-6 times.
    SELECT DISTINCT
        i.IncidentID,
        CAST(i.Victims AS UNSIGNED) AS Victims,
        cr.`Crime Name1`,
        cr.`Crime Name2`
    FROM `incident table` i
    JOIN `linking table` lt ON i.IncidentID = lt.IncidentID
    JOIN `crime table` cr   ON lt.`Crime ID` = cr.CrimeID
    WHERE cr.`Crime Name2` <> ''   -- drop the blank-name duplicate of "Police Information"
) AS ct
GROUP BY ct.`Crime Name1`, ct.`Crime Name2`
ORDER BY Total_Incidents DESC, Total_Victims DESC;

SELECT * FROM crime_type_summary;




-- Block addresses with the most reported incidents
-- Totals reported incidents and victims at each school block address, plus how
-- many of those incidents were crimes against a person. Only addresses with
-- 5 or more reported incidents are shown.

#Third view


USE mydb;
CREATE OR REPLACE VIEW school_incident_summary AS
SELECT
    l.`Block Address`                      AS Block_Address,
    l.City                                 AS City,
    l.ZipCode                              AS Zip_Code,
    s.Sector                               AS Sector,
    COUNT(i.IncidentID)                    AS Total_Incidents,
    SUM(CAST(i.Victims AS UNSIGNED))       AS Total_Victims,
    SUM(pc.IncidentID IS NOT NULL)         AS Crimes_Against_Person
FROM `incident table` i
JOIN `location table` l ON i.LocationID = l.LocationID
JOIN `sector table`   s ON l.SectorID   = s.SectorID
LEFT JOIN (
    SELECT DISTINCT lt.IncidentID
    FROM `linking table` lt
    JOIN `crime table` cr ON lt.`Crime ID` = cr.CrimeID
    WHERE cr.`Crime Name1` = 'Crime Against Person'
) AS pc ON pc.IncidentID = i.IncidentID
GROUP BY l.`Block Address`, l.City, l.ZipCode, s.Sector
HAVING COUNT(i.IncidentID) >= 5
ORDER BY Total_Incidents DESC, Total_Victims DESC;

SELECT Block_Address, City, Zip_Code, Sector, Total_Incidents, Total_Victims, Crimes_Against_Person
FROM school_incident_summary;


USe mydb;

#Fourth View

CREATE OR REPLACE VIEW crime_hotspot_analysis AS
-- Further more they will be able to look and analyse crime hotspots based on the count of 
-- incidents and victims. 

SELECT
    s.`Sector`,
    cr.`Crime Name1`,
    cr.`Crime Name2`,
    COUNT(distinct i.`IncidentID`) as Total_Incidents,
    SUM(i.`Victims`) as Total_Victims



from `Incident Table` i


join `Linking Table` lt
    on i.`IncidentID` = lt.`IncidentID`

JOIN `Crime Table` cr
    ON lt.`Crime ID` = cr.`CrimeID`

JOIN `Location Table` l
    ON i.`LocationID` = l.`LocationID`

JOIN `Sector Table` s
    ON l.`SectorID` = s.`SectorID`
    
    

Group by
    s.`Sector`,
    cr.`Crime Name1`,
    cr.`Crime Name2`



Order by Total_Incidents DESC;

-- This Query essentially helps police identify the hotspots in the area
-- by conting the total incidents from greatest to leaset in particular sectors,
-- that way the are able to see the most common crimes in a certain sector.
-- It allows them to allocate police dispatch effectively, as well as calculate the total
-- number of victims affected and the gravity of a crime, 

#Fifth View

USE mydb;

-- fifth queryy 
-- gets the incidents with the highest number of victims above the average

CREATE OR REPLACE VIEW high_victim_incidents AS
SELECT DISTINCT
i.IncidentID,
i.`CR Number`,
CAST(i.Victims AS UNSIGNED) AS victim_count,

cr.`crime name1` AS offense_category,
cr.`crime name2` AS offense_type,
cr.`crime name3` AS offense_description,

l.`block address`,
l.city,
l.state,
l.place
FROM `incident table` i

JOIN `linking table` lt ON i.IncidentID = lt.IncidentID

JOIN `crime table` cr ON lt.`Crime ID` = cr.CrimeID

JOIN `location table` l ON i.LocationID = l.LocationID

WHERE CAST(i.Victims AS UNSIGNED) >

-- subquery for req? 
(
SELECT AVG(CAST(Victims AS UNSIGNED))
FROM `incident table`

)

AND cr.`crime name2` <> ''; -- excludes records w/o any offense type


SELECT * FROM high_victim_incidents

ORDER BY victim_count DESC;