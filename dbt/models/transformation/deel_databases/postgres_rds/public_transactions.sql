{{config({
    "materialised": "table",
    "database": "transformation",
    "schema": "postgres_rds"
  })
}}


select 'transactions' as tt, 12 as val
--from RAW.POSTGRES_RDS_PUBLIC.CONTRACT;