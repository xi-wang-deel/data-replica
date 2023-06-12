{{ config(
    materialized = "table",
    schema = "dbt_cleaning_inputs",
    tags = ["hourly", "test_prod_data"]
) }}

select distinct
    org.id as test_org_id,
    org.name as test_org_name,
    'Organization created by test profile ID'::varchar(39) as source,
    org._fivetran_synced as updated_at
from
    {{ ref('stg_test_profiles') }} pr
    join {{ source('deel_public', 'organizations') }} org
        on org.creatorid = pr.test_profile_id
