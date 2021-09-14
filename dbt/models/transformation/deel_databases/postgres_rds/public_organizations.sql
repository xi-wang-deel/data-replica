{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select id,
       createdat as created_at,
       updatedat as updated_at,
       name,
       extractedlegalcompanyname as legal_company_name,
       extracteddomain as domain,
       type
from {{ source('postgres_rds_public', 'organizations') }}
where deletedat is null