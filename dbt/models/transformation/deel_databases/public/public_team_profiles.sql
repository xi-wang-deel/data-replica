{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select role,
       profileid as profile_id,
       teamid as team_id,
       approver
from {{ source('postgres_rds_public', 'teamprofiles') }}