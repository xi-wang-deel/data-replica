-- int_churn_reasons

{{ config(
    materialized = 'view',
    schema = 'success',
    unique_key = 'churn_reasons_id',
    tags = ['daily'],
) }}

with gainsight_churn_reasons as (
    select *
    from {{ ref('int_gainsight_churn_reasons') }}
),

vitally_historical_reasons as ( -- use a exists statement to ONLY include Vitally churn reasons that are not present in the Gainsight data
    select *
    from {{ ref('int_vitally_churn_reasons') }}
    where not exists (select 1 from gainsight_churn_reasons where gainsight_churn_reasons_id = vitally_churn_reasons_id)
),

final as (
    select
        gainsight_churn_reasons_id as churn_reasons_id,
        organization_id,
        last_churn_month,
        churned_reason,
        churned_sub_reason,
        churned_addressable,
        root_system
    from gainsight_churn_reasons

    union all

    select
        vitally_churn_reasons_id as churn_reasons_id,
        organization_id,
        last_churn_month,
        churned_reason,
        churned_sub_reason,
        churned_addressable,
        root_system
    from vitally_historical_reasons
)

select *
from final
