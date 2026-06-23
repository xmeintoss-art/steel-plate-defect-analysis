create DATABASE steel_defects;
use steel_defects;
Select * from faults_processed1 limit 5;

-- Query 1: Count of each defect type ordered by frequency
SELECT  defect_type,count(*) as count  FROM faults_processed1 group by defect_type order by count asc;

-- Query 2: Average plate thickness per defect type
SELECT defect_type, AVG(Steel_Plate_Thickness) AS avg_thickness
FROM faults_processed1 GROUP BY defect_type ORDER BY avg_thickness DESC;

-- Query 3: Defect with hightest avg luminosity
SELECT defect_type, AVG(sum_of_Luminosity )  AS avg_luminosity
FROM faults_processed1 GROUP BY defect_type ORDER BY avg_luminosity limit 1;
-- Stains show highest avg luminosity (~2486) likely due to 
-- oxide/chemical residue causing high contrast under imaging sensors

-- Query 4: for showing which defect has more pixel area
SELECT Steel_Plate_Thickness, Pixels_areas, defect_type 
FROM faults_processed1  ORDER BY Pixels_areas desc  limit 10;
-- k-scratch has more pixels_area as it runs longitudanal to rolling direction.

-- Query 5: defects above average plate thickness.
SELECT defect_type, COUNT(*) AS count FROM faults_processed1
WHERE Steel_Plate_Thickness > (SELECT AVG(Steel_Plate_Thickness) FROM faults_processed1)
GROUP BY defect_type ORDER BY count DESC;
-- this table is showing how many defects are there on a plate where the thickness of the plate is more then avg thikness,
-- other faults and bumps dominates as on thicker plate degassing can occur rather then thin plates ,
-- gas may have not able to reach upto surface, and due in thicker plates rooling can be difficult resulting in edge craking and wrinkling.
-- k-scratch and stains have only 1 count as they are more surface orenited.


-- Query 6 — Percentage share of each defect type
SELECT defect_type, COUNT(*) AS defect_count,
    ROUND(COUNT(*) * 100.0 /(SELECT COUNT(*) FROM faults_processed1),2) AS percentage_share
FROM faults_processed1
GROUP BY defect_type
ORDER BY percentage_share DESC;

-- Query 7 — Defects below average Pixels_Areas per defect type
SELECT defect_type,COUNT(*) AS count
FROM faults_processed1 
WHERE pixels_areas < (SELECT AVG(pixels_areas) FROM faults_processed1)
GROUP BY defect_type
ORDER BY count desc;
-- Query 8 — Minimum and Maximum Steel Plate Thickness per Defect Type

-- Query 9 — Luminosity Range per Defect Type
SELECT defect_type,MAX(Sum_of_Luminosity) AS max_luminosity,MIN(Sum_of_Luminosity) AS min_luminosity,
    MAX(Sum_of_Luminosity) - MIN(Sum_of_Luminosity) AS luminosity_range
FROM faults_processed1
GROUP BY defect_type
ORDER BY luminosity_range DESC;
