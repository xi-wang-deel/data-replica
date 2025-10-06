-- rpt_order_form_revenue_stream_realization_monthly
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    unique_key = 'unique_key',
    tags = ['salesforce']
) }}


with stream_mapping as (
    select * from {{ ref('stg_seeds_business_units_product_code_mapping') }}
),

revenue_stream_product_codes as (
    select
        revenue_stream_id,
        array_agg(distinct domain_product_name) as product_codes_mapped_array,
        listagg(distinct domain_product_name, ', ') within group (order by domain_product_name) as product_codes_mapped
    from stream_mapping
    group by all
),

revenue_streams as (
    select * from {{ ref('stg_deel_revenue__revenue_streams') }}
),

committed_monthly as (
    select
        pm.reporting_month,
        coalesce(pm.organization_id::int::text, 'no_organization_attributed') as organization_id,
        coalesce(rs.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(rs.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        sm.revenue_stream_id,

        sum(pm.committed_revenue_usd) as committed_revenue_usd,
        sum(pm.committed_recurring_revenue_usd) as committed_recurring_revenue_usd,
        sum(pm.committed_one_time_revenue_usd) as committed_one_time_revenue_usd,
        sum(pm.committed_primary_recurring_quantity) as committed_primary_recurring_quantity
    from {{ ref('int_order_form_products_monthly') }} as pm
        left join stream_mapping as sm
            on pm.product_code = sm.domain_product_name
        left join revenue_streams as rs
            on sm.revenue_stream_id = rs.revenue_stream_id
    where
        pm.is_valid_order_form_today
        and pm.product_code is not null
    group by all
),

revenue_monthly as (
    select
        date_trunc(month, frb.revenue_date) as reporting_month,
        coalesce(frb.organization_id::int::text, 'no_organization_attributed') as organization_id,
        coalesce(rs.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(rs.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        -- adjustments to revenue_stream_id
        case
            -- salesforce only has 1 product code for GP, which we have mapped to 36 since ~95% of revenue is still in 36
            when frb.revenue_stream_id = 137 then 36
            else frb.revenue_stream_id
        end as revenue_stream_id,
        array_agg(distinct frb.revenue_stream_id) as original_revenue_stream_ids_array,

        sum(frb.revenue_in_usd) as revenue_usd,
        sum(case when rs.is_recurring then frb.revenue_in_usd end) as recurring_revenue_usd
    from {{ ref('fact_revenues_base') }} as frb
        left join revenue_streams as rs
            on frb.revenue_stream_id = rs.revenue_stream_id
    group by all
),

combined as (
    select
        coalesce(c.reporting_month, r.reporting_month) as reporting_month,
        coalesce(c.organization_id, r.organization_id) as organization_id,
        coalesce(c.business_unit, r.business_unit) as business_unit,
        coalesce(c.primary_product_code, r.primary_product_code) as primary_product_code,
        coalesce(c.revenue_stream_id, r.revenue_stream_id) as revenue_stream_id,
        r.original_revenue_stream_ids_array,

        pc.product_codes_mapped_array,
        pc.product_codes_mapped,

        coalesce(c.committed_revenue_usd, 0) as committed_revenue_usd,
        coalesce(c.committed_recurring_revenue_usd, 0) as committed_recurring_revenue_usd,
        coalesce(c.committed_one_time_revenue_usd, 0) as committed_one_time_revenue_usd,
        coalesce(c.committed_primary_recurring_quantity, 0) as committed_primary_recurring_quantity,

        coalesce(r.revenue_usd, 0) as revenue_usd,
        coalesce(r.recurring_revenue_usd, 0) as recurring_revenue_usd

    from committed_monthly as c
        full join revenue_monthly as r
            on
                c.reporting_month = r.reporting_month
                and c.organization_id = r.organization_id
                and c.business_unit = r.business_unit
                and c.primary_product_code = r.primary_product_code
                and c.revenue_stream_id = r.revenue_stream_id
        left join revenue_stream_product_codes as pc
            on coalesce(c.revenue_stream_id, r.revenue_stream_id) = pc.revenue_stream_id
    group by all
),

add_realization as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id',
        'business_unit', 'primary_product_code', 'revenue_stream_id']) }}
            as unique_key,
        *,

        -- only make a comparison if there is a commitment and there is a mapping to product codes
        committed_revenue_usd > 0 and product_codes_mapped_array is not null as has_realization_comparison,

        -- two versions of realization: revenue and recurring revenue
        iff(has_realization_comparison, revenue_usd, 0) as net_realized_commitment_usd,
        least(committed_revenue_usd, net_realized_commitment_usd)
            as gross_realized_commitment_usd,
        greatest(committed_revenue_usd - net_realized_commitment_usd, 0)
            as under_realized_commitment_usd,
        greatest(net_realized_commitment_usd - committed_revenue_usd, 0)
            as over_realized_commitment_usd,

        committed_recurring_revenue_usd > 0 and product_codes_mapped_array is not null as has_recurring_realization_comparison,
        iff(has_recurring_realization_comparison, recurring_revenue_usd, 0) as net_realized_recurring_commitment_usd,
        least(committed_recurring_revenue_usd, net_realized_recurring_commitment_usd)
            as gross_realized_recurring_commitment_usd,
        greatest(committed_recurring_revenue_usd - net_realized_recurring_commitment_usd, 0)
            as under_realized_recurring_commitment_usd,
        greatest(net_realized_recurring_commitment_usd - committed_recurring_revenue_usd, 0)
            as over_realized_recurring_commitment_usd

    from combined
),

final as (
    select
        b.*,

        -- activatable: recurring only

        -- determines which month of recurring revenues to compare to
        case
            when b.committed_recurring_revenue_usd = 0 then null
            when b.reporting_month < date_trunc(month, current_date) then b.reporting_month -- for past months, use the same past month
            else date_trunc(month, current_date) - interval '1 month' -- for future months, use most recent completed month
        end as activated_comparison_month,

        cmp_month.recurring_revenue_usd as net_activated_recurring_revenue_usd,
        least(b.committed_recurring_revenue_usd, net_activated_recurring_revenue_usd) as gross_activated_recurring_revenue_usd,
        b.committed_recurring_revenue_usd - gross_activated_recurring_revenue_usd as activatable_recurring_revenue_usd

    from add_realization as b
        left join combined as cmp_month
            on
                activated_comparison_month = cmp_month.reporting_month
                and b.organization_id = cmp_month.organization_id
                and b.business_unit = cmp_month.business_unit
                and b.primary_product_code = cmp_month.primary_product_code
                and b.revenue_stream_id = cmp_month.revenue_stream_id
)

select * from final
