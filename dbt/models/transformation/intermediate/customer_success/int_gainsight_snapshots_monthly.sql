-- int_gainsight_snapshots_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with monthly_snapshots as (
    select
        date_trunc('month', partition_date) as reporting_month,
        partition_date as reporting_date,
        to_varchar(organization_id) as organization_id,
        iff(
            csm_segment in ('smb - scale', 'smb - pooled scale'),
            'smb - pooled scale',
            csm_segment
        ) as csm_client_segment,
        csm_journey,
        churned_reason as churn_main_reason,
        churned_sub_reason as churn_sub_reason
    from
        {{ ref('int_gs_company_history') }}
    qualify
        row_number() over (partition by organization_id, reporting_month order by reporting_date desc) = 1
),

final as (
    select distinct
        -- IDs --
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id']) }} as unique_key,
        organization_id,

        -- Strings --
        csm_client_segment,
        csm_journey,
        churn_main_reason,
        churn_sub_reason,

        -- Dates / Timestamps --
        reporting_month

    from
        monthly_snapshots
)

select *

from
    final
