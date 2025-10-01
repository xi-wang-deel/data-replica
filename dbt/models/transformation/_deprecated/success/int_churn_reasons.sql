-- int_churn_reasons

{{ config(
    materialized = 'view',
    schema = 'customer_success',
    unique_key = 'churn_reasons_id',
    tags = ['daily'],
    enabled = false
) }}

with gainsight_churn_reasons as (
    select
        gainsight_churn_reasons_id as churn_reasons_id,
        organization_id,
        last_churn_month,
        churned_reason,
        churned_sub_reason,
        churned_addressable,
        root_system
    from {{ ref('int_gainsight_churn_reasons') }}
)

select *
from gainsight_churn_reasons
