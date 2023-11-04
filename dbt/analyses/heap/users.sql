{{ config(
    materialized = "table",
    schema = "heap",
    tags = ["daily", "heap"]
) }}

select
    user_id as heap_user_id,
    joindate as heap_join_date,
    last_modified as heap_last_modified,
    identity as heap_identity,
    handle as heap_handle,
    email as heap_email,
    account as heap_account,
    deel_internal as heap_internal,

    -- additional parameters
    google_optimize_dsywoj3qqtkxegzjwn2bza as parameter_ab_coverage_picker,
    google_optimize_nfjvbqofqvwr4qz23evg3g as parameter_ab_premium_pricing
from
    {{ source('heap', 'users') }}
