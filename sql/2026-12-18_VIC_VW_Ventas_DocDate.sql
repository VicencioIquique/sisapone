-- =====================================================================
-- Agrega la columna DocDate a VIC_VW_VtasD_CIF y VIC_VW_Ventas.
--
-- Motivo: el informe "Comparativo de ventas" (index.php?opc=compaVenta)
-- necesita cortar el mes en curso al mismo dia en los años anteriores
-- (ej.: 18 de diciembre -> todos los diciembres hasta el dia 18).
--
-- - La columna se agrega AL FINAL para no mover posiciones.
-- - Ninguna vista dependiente usa SELECT * ni SCHEMABINDING (revisado
--   2026-12-18), asi que no hay que refrescar otras vistas.
-- - ALTER VIEW mantiene los permisos existentes.
-- - DocDate sale de VIC_VW_VtasDT (mayorista) y VIC_VW_VtasD_RPRO (retail).
--   Agregarla al GROUP BY de VIC_VW_VtasD_CIF no cambia la agrupacion:
--   la fecha es unica por documento (DocEntry).
-- =====================================================================
USE SBO_Imp_Eximben_SAC;
GO

ALTER VIEW [dbo].[VIC_VW_VtasD_CIF] AS
SELECT
       VTA.Empresa                                  [Empresa]
      ,VTA.Periodo                                  [Periodo]
      ,VTA.WhsCode                                  [WhsCode]
      ,VTA.TipoVenta                                [TipoVenta]
      ,VTA.AreaNegocio                              [AreaNegocio]
      ,VTA.TipoProducto                             [TipoProducto]
      ,VTA.Marca                                    [Marca]
      ,VTA.Proveedor                                [Proveedor]
      ,VTA.BrandManager                             [BrandManager]
      ,VTA.Linea                                    [Linea]
      ,VTA.SubLinea                                 [SubLinea]
      ,VTA.ItemCode                                 [ItemCode]
      ,VTA.ItemName                                 [ItemName]
      ,VTA.FrgnName                                 [FrgnName]
      ,VTA.ObjType                                  [ObjType]
      ,VTA.DocEntry                                 [DocEntry]
      ,VTA.LineNum                                  [LineNum]
      ,VTA.Quantity                                 [Quantity]
      ,VTA.LineTotalLC                              [Total_CLP]
      ,VTA.LineTotalSC                              [Total_USD]
      ,ISNULL(SUM(-LOT.BatchQty * LOT.CIF_Price),0) [CtoVtaCIF]
      ,VTA.Emp_Relacionada                          [Emp_Relacionada]
      ,VTA.Segmento                                 [Segmento]
      ,VTA.Status                                   [Status]
      ,VTA.DocNum                                   [DocNum]
      ,VTA.CardCode                                 [CardCode]
      ,VTA.CardName                                 [CardName]
      ,VTA.DocDate                                  [DocDate]
     /*,CASE VTA.CardCode
         WHEN 'C79895090'   THEN 'TRASAPASO' -- Traspaso a Servimex
         WHEN 'C96526630'   THEN 'SRF'       -- SRF Local 2 Aeropuerto
         WHEN 'C96526630-5' THEN 'SRF'       -- SRF Local 8 Aeropuerto
         ELSE 'REXPEDICION'
       END                                          [TipoDocto]*/
  FROM      VIC_VW_VtasDT      VTA
  LEFT JOIN VIC_VW_MovLotesT   LOT  ON VTA.Empresa         = LOT.Empresa
                                   AND VTA.ObjType         = LOT.DocType
                                   AND VTA.DocEntry        = LOT.DocEntry
                                   AND VTA.LineNum         = LOT.DocLineNum
 WHERE 1 = 1
 GROUP BY
       VTA.Empresa
      ,VTA.Periodo
      ,VTA.WhsCode
      ,VTA.TipoVenta
      ,VTA.AreaNegocio
      ,VTA.TipoProducto
      ,VTA.Marca
      ,VTA.Proveedor
      ,VTA.BrandManager
      ,VTA.Linea
      ,VTA.SubLinea
      ,VTA.ItemCode
      ,VTA.ItemName
      ,VTA.FrgnName
      ,VTA.ObjType
      ,VTA.DocEntry
      ,VTA.LineNum
      ,VTA.Quantity
      ,VTA.LineTotalLC
      ,VTA.LineTotalSC
      ,VTA.Emp_Relacionada
      ,VTA.Segmento
      ,VTA.Status
      ,VTA.DocNum
      ,VTA.CardCode
      ,VTA.CardName
      ,VTA.DocDate
GO

ALTER VIEW [dbo].[VIC_VW_Ventas] AS
SELECT
       Empresa                                             [Empresa]
      ,Periodo                                             [Periodo]
      ,WhsCode                                             [WhsCode]
      ,TipoVenta                                           [TipoVenta]
      ,AreaNegocio                                         [AreaNegocio]
      ,TipoProducto                                        [TipoProducto]
      ,Marca                                               [Marca]
      ,Segmento                                            [Segmento]
      ,Status                                              [Status]
      ,Proveedor                                           [Proveedor]
      ,BrandManager                                        [BrandManager]
      ,Linea                                               [Linea]
      ,SubLinea                                            [SubLinea]
      ,ItemCode                                            [ItemCode]
      ,ItemName                                            [ItemName]
      ,FrgnName                                            [FrgnName]
      ,ObjType                                             [ObjType]
      ,DocEntry                                            [DocEntry]
      ,LineNum                                             [LineNum]
      ,Quantity                                            [Quantity]
      ,Total_CLP                                           [Total_CLP]
      ,Total_USD                                           [Total_USD]
      ,CtoVtaCIF                                           [CtoVtaCIF]
      ,DocDate                                             [DocDate]
     -- ,TipoDocto	                                       [TipoDocto]
      --,DocEntry                                            [TransId]
  FROM SBO_Imp_Eximben_SAC..VIC_VW_VtasD_CIF
 WHERE 1 = 1
   AND Emp_Relacionada = 'N'
   AND TipoVenta = 'Mayorista'
--
UNION ALL
--
SELECT
       Empresa      COLLATE SQL_Latin1_General_CP850_CI_AS [Empresa]
      ,Periodo      COLLATE SQL_Latin1_General_CP850_CI_AS [Periodo]
      ,WhsCode      COLLATE SQL_Latin1_General_CP850_CI_AS [WhsCode]
      ,TipoVenta                                           [TrripoVenta]
      ,AreaNegocio                                         [AreaNegocio]
      ,TipoProducto                                        [TipoProducto]
      ,Marca                                               [Marca]
      ,Segmento                                            [Segmento]
      ,Status                                              [Status]
      ,Proveedor                                           [Proveedor]
      ,BrandManager                                        [BrandManager]
      ,Linea                                               [Linea]
      ,SubLinea                                            [SubLinea]
      ,ItemCode     COLLATE SQL_Latin1_General_CP850_CI_AS [ItemCode]
      ,ItemName                                            [ItemName]
      ,FrgnName                                            [FrgnName]
      ,ObjType                                             [ObjType]
      ,DocNum                                              [DocNum]
      ,LineNum                                             [LineNum]
      ,Cantidad                                            [Quantity]
      ,TotalCLP                                            [Total_CLP]
      ,TotalUSD                                            [Total_USD]
      ,TotalCiF                                            [CtoVtaCIF]
      ,DocDate                                             [DocDate]
      --,TipoDocto    COLLATE SQL_Latin1_General_CP850_CI_AS [TipoDocto]
     -- ,TransId                                             [TransId]
  FROM SBO_Imp_Eximben_SAC..VIC_VW_VtasD_RPRO
GO

-- Verificacion rapida (no lee datos):
-- SELECT TOP 0 DocDate FROM SBO_Imp_Eximben_SAC.dbo.VIC_VW_Ventas;
