-- int_gainsight_snapshots_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with monthly_snapshots as (
    select distinct
        date_trunc('month', partition_date) as reporting_month,
        partition_date as reporting_date,
        to_varchar(organization_id_2_gc) as organization_id,
        iff(
            lower(csm_client_segment_gc) in ('smb - scale', 'smb - pooled scale'),
            'smb - pooled scale',
            lower(csm_client_segment_gc)
        ) as csm_client_segment

    from
        {{ ref('stg_gainsight_deel__company_history') }}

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

        -- Dates / Timestamps --
        reporting_month

    from
        monthly_snapshots
)

select *

from
    final
