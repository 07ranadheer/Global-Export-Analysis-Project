

SELECT FT. [HSCode]
      ,FT.[Commodity_Code]
      --COMMODITY DESCRIPTION
      ,DM.Commodity
      ,FT.[State_Code]
      --STATE DESCRIPTION
      ,DS.State_Description
      ,FT.[Supplier_Code]
      --SUPPLIER DESCRIPTION
      ,DSU.Supplier_Description
      ,FT.[Region_Code]
      -- REGION DESCRIPTION
      ,DR.Region_Description
      ,FT.[Country_Code]
      --COUNTRY DESCRIPTION
      ,DC.Country_Description
      ,FT.[Exported_To_Code]
      --EXPORTED TO DESCRIPTION
      ,FT.[Exported_Month]
      ,FT.[Year]
      -- CALENDER DESCRIPTION
      ,DCA.Quarter
      ,DCA.Short_Month
      ,DCA.Year_Month
      ,DCA.Year_Quarter
      ,FT.[Export_Mode]
      --TRANSPORTATION
      ,DT.Export_Mode_Description
      ,FT.[Material_Type_Code]
      --MATERIAL DESCRIPTION
      ,DMT.Material_Type
      ,FT.[Unit_of_Measure_UoM]
      ,FT.[From_Currency]
      ,FT.[To_Currency]
      --EXCHANGE RATE
      ,DER.Exchange_Rate
      ,ROUND(FT.[Price],2) AS Price
      ,FT.[Quantity]
      ,FT.[Freight_Charges_In]


      ,ROUND(
            FT.Price * FT.Quantity, 2
        ) AS Total_Sales,
--Freight_Charges
ROUND(
            FT.Price * FT.Quantity * (FT.Freight_Charges_In / 100), 2
        ) AS Freight_Charges,

		--Duty Charges
        ROUND(
            FT.Price * FT.Quantity *
            CASE
                WHEN FT.Quantity BETWEEN 1 AND 25 THEN 0.005
                WHEN FT.Quantity BETWEEN 26 AND 50 THEN 0.01
                WHEN FT.Quantity BETWEEN 51 AND 100 THEN 0.015
                WHEN FT.Quantity BETWEEN 101 AND 200 THEN 0.02
                WHEN FT.Quantity > 200 THEN 0.025
                ELSE 0
            END, 2
        ) AS Duty_Charges,
  CASE
   WHEN DC.Country_code in('MA','NM') THEN 'EAST AFRICA'
   ELSE DR.REGION_DESCRIPTION
   END AS NEWREGION

   ,CASE 
   WHEN DMT.Material_Type = 'NA' THEN 'Under Processing'
        ELSE DMT.Material_Type
    END AS Material_Type

  FROM [IntenationalExportDB].[dbo].[EXP-FCT-EXPORTS ANALYSIS] AS FT

  LEFT OUTER JOIN [dbo].[DIM-COMMODITY] DM
  ON FT.Commodity_Code=DM.Commodity_Code

  LEFT OUTER JOIN [dbo].[DIM-STATE] DS
  ON FT.State_Code=DS.STATE_CODE

  LEFT OUTER JOIN [dbo].[DIM-SUPPLIER] DSU
  ON FT.Supplier_Code=DSU.Supplier_Code

  LEFT OUTER JOIN [dbo].[DIM-REGION] DR
  ON FT.Region_Code=DR.Region_Code

  LEFT OUTER JOIN [dbo].[DIM-COUNTRY] DC
  ON FT.Country_Code=DC.Country_Code

  LEFT OUTER JOIN [dbo].[DIM-EXPORTED TO] DE
  ON FT.Exported_To_Code=DE.Exported_To_Code

  LEFT OUTER JOIN [dbo].[DIM-CALENDAR] DCA
  ON FT.Exported_Month= DCA.Exported_Month

  LEFT OUTER JOIN [dbo].[DIM-MATERIAL TYPE] DMT
  ON FT.Material_Type_Code=DMT.MATERIAL_CODE

  LEFT OUTER JOIN [dbo].[DIM-TRANSPORTATION] DT
  ON FT.Export_Mode=DT.Export_Mode

  LEFT OUTER JOIN [dbo].[DIM-EXCHANGE RATE] DER
  ON FT.From_Currency=DER.From_Currency 

  WHERE DM.Commodity NOT IN ('IRON', 'STEEL' ,'GOLD')
  