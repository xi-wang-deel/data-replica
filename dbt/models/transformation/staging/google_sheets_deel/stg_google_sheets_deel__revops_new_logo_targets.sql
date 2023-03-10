{{ config(
    materialized = "view",
    schema = "google_sheets_deel",
    tags = ["daily"]
) }}

select
    to_date(month, 'mm/dd/yyyy') as target_month,
    geography as region,
    region as sub_region,
    segment,
    tier,
    plan_new_org as target_per_org,
    plan_new_org_per_ae as target_per_ae
from -- raw.google_sheets.revops_new_logo_targets
    {{ source('google_sheets', 'revops_new_logo_targets') }}
