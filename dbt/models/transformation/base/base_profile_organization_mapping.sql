{{ config(
    materialized = "view",
    schema = "base",
    tags = ["hourly", "snapshot"]
) }}


select distinct
    profile_id,
    organization_id,
    profile_type
from {{ ref('base_profile_organization_contract_mapping') }}