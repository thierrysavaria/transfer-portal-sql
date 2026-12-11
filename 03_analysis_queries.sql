-- Transfer portal analysis queries (SQL Server / T-SQL)
USE college_hockey_portal;
GO

-- 1. Age factor: do seniors (YOE 1) keep their production better than sophomores (YOE 3)?
SELECT Pos, YOE, COUNT(*) AS Player_Count,
       ROUND(AVG(Pts * 1.0 / NULLIF(GP, 0)), 2) AS Avg_Old_PPG,
       ROUND(AVG(Subsequent_PPG), 2) AS Avg_New_PPG,
       ROUND(AVG(Subsequent_PPG / NULLIF(Pts * 1.0 / NULLIF(GP, 0), 0)), 3) AS Retention_Rate
FROM master_matched_skaters_standardized
WHERE GP >= 10 AND Subsequent_GP >= 10
GROUP BY Pos, YOE
ORDER BY Pos, YOE;

-- 2. Stats inflators: schools whose players lose the most production after transferring.
SELECT Team AS Old_School, Pos, COUNT(*) AS Total_Transfers_Out,
       ROUND(AVG(Pts * 1.0 / NULLIF(GP, 0)), 3) AS Avg_PPG_at_Old_School,
       ROUND(AVG(Subsequent_PPG), 3) AS Avg_PPG_at_New_School,
       ROUND(AVG(Subsequent_PPG - Pts * 1.0 / NULLIF(GP, 0)), 3) AS PPG_Efficiency_Diff
FROM master_matched_skaters_standardized
WHERE GP >= 10 AND Subsequent_GP >= 10 AND Pts > 0
GROUP BY Team, Pos
HAVING COUNT(*) >= 5
ORDER BY PPG_Efficiency_Diff ASC;

-- 3. Intra-conference loyalty: who keeps talent in house?
SELECT original_league, Pos,
       SUM(CASE WHEN original_league = new_league THEN 1 ELSE 0 END) AS Stayed_In_Conference,
       SUM(CASE WHEN original_league <> new_league THEN 1 ELSE 0 END) AS Left_Conference,
       ROUND(CAST(SUM(CASE WHEN original_league = new_league THEN 1 ELSE 0 END) AS FLOAT) / COUNT(*), 3) AS Loyalty_Rate
FROM master_matched_skaters_standardized
WHERE original_league IS NOT NULL AND new_league IS NOT NULL
GROUP BY original_league, Pos
ORDER BY Loyalty_Rate DESC;

-- 4. Biggest impact transfers (top 10 forwards, top 5 defencemen).
SELECT TOP 10 Name, Pos, Year AS Portal_Year, Team AS Old_Team, EP_Team AS New_Team,
       Subsequent_GP AS New_GP, ROUND(Subsequent_PPG, 2) AS New_PPG
FROM master_matched_skaters_standardized
WHERE Subsequent_GP >= 10 AND Pos = 'F'
ORDER BY Subsequent_PPG DESC;

SELECT TOP 5 Name, Pos, Year AS Portal_Year, Team AS Old_Team, EP_Team AS New_Team,
       Subsequent_GP AS New_GP, ROUND(Subsequent_PPG, 2) AS New_PPG
FROM master_matched_skaters_standardized
WHERE Subsequent_GP >= 10 AND Pos = 'D'
ORDER BY Subsequent_PPG DESC;

-- 5. Net transfer balance by conference and position.
SELECT COALESCE(Inbound.new_league, Outbound.original_league) AS Conference,
       COALESCE(Inbound.Pos, Outbound.Pos) AS Position,
       ISNULL(Outbound.Lost, 0) AS Players_Lost,
       ISNULL(Inbound.Gained, 0) AS Players_Gained,
       ISNULL(Inbound.Gained, 0) - ISNULL(Outbound.Lost, 0) AS Net_Balance
FROM (SELECT new_league, Pos, COUNT(*) AS Gained
      FROM master_matched_skaters_standardized
      WHERE new_league IS NOT NULL GROUP BY new_league, Pos) Inbound
FULL OUTER JOIN
     (SELECT original_league, Pos, COUNT(*) AS Lost
      FROM master_matched_skaters_standardized
      WHERE original_league IS NOT NULL GROUP BY original_league, Pos) Outbound
  ON Inbound.new_league = Outbound.original_league AND Inbound.Pos = Outbound.Pos
ORDER BY Net_Balance DESC;

-- 6. Conference pipeline: the busiest routes for defencemen.
SELECT TOP 10 original_league AS From_Conf, new_league AS To_Conf, Pos, COUNT(*) AS Player_Count
FROM master_matched_skaters_standardized
WHERE original_league <> new_league AND Pos = 'D'
GROUP BY original_league, new_league, Pos
ORDER BY Player_Count DESC;

-- 7. Upward mobility: producers who moved from the two lower conferences to the two upper ones.
SELECT Name, Pos, original_league, new_league, Subsequent_PTS
FROM master_matched_skaters_standardized
WHERE original_league IN ('PRA', 'MID') AND new_league IN ('NOR', 'LAK') AND Subsequent_PTS >= 15
ORDER BY Subsequent_PTS DESC;

-- 8. Winners and losers: feeder programs (most players lost) versus destinations.
SELECT TOP 50 COALESCE(Incoming.EP_Team, Outgoing.Original_Team) AS School,
       COALESCE(Incoming.Pos, Outgoing.Pos) AS Position,
       COALESCE(Outgoing.Total_Outgoing, 0) AS Players_Lost,
       COALESCE(Incoming.Total_Incoming, 0) AS Players_Gained,
       COALESCE(Incoming.Total_Incoming, 0) - COALESCE(Outgoing.Total_Outgoing, 0) AS Net_Balance
FROM (SELECT EP_Team, Pos, COUNT(*) AS Total_Incoming
      FROM master_matched_skaters_standardized WHERE EP_Team IS NOT NULL GROUP BY EP_Team, Pos) Incoming
FULL OUTER JOIN
     (SELECT Team AS Original_Team, Pos, COUNT(*) AS Total_Outgoing
      FROM master_matched_skaters_standardized WHERE Team IS NOT NULL GROUP BY Team, Pos) Outgoing
  ON Incoming.EP_Team = Outgoing.Original_Team AND Incoming.Pos = Outgoing.Pos
ORDER BY Players_Lost DESC;
