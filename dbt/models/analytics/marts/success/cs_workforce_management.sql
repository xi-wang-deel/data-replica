-- cs_workforce_management.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with

/*----SEEDS----*/
product_weight as (
    select *

    from {{ ref('cs_workforce_management__product_weight') }}
),

thresholds as (
    select *

    from {{ ref('cs_workforce_management__thresholds') }}
),
/*-------------*/

dim_date as (
    select *

    from
        {{ ref('dim_date') }}

    where
        (
            is_month_last_day_or_now = 1
            or date = dateadd(day, -1, current_date)
        )
        and date < current_date
),

int_cs_base_monthly as (
    select
        date_trunc('month', icb.reporting_date) as reporting_month,
        icb.reporting_date,
        icb.account_id,
        icb.organization_id,
        icb.account_csm_id,
        -- Scale accounts count as 'SMB L3' from a weight perspective, but are still flagged as is_scale
        case
            when icb.csm_segment like '%scale%' then 'smb l3'
            else icb.csm_segment
        end as client_csm_segment,
        case
            when icb.csm_segment like '%ent%' then 'ent'
            when icb.csm_segment like '%mm%' then 'mm'
            when icb.csm_segment like '%smb%' then 'smb'
        end as client_ts_segment,
        case
            when icb.csm_segment like '%l1%' then 'l1'
            when icb.csm_segment like '%l2%' then 'l2'
            when icb.csm_segment like '%l3%' then 'l3'
            when icb.csm_segment like '%scale%' then 'l3'
        end as client_revenue_segment,
        icb.csm_segment like '%scale%' as is_scale,
        icb.account_csm_name as csm_name,
        icb.account_csm_email as csm_email,
        icb.account_csm_manager_name as csm_manager_name,
        icb.cs_role as csm_job_title_adjusted,
        case
            when icb.cs_role = 'senior_csm' then 'l1'
            when icb.cs_role = 'csm' then 'l2'
            when icb.cs_role = 'associate_csm' then 'l3'
        end as csm_job_title_client_revenue_segment,
        iff(
            (
                lower(icb.account_owner_region) in ('ams')
                or lower(icb.account_owner_region) is null
            ),
            '(unknown)',
            lower(icb.account_owner_region)
        ) as account_owner_region,
        iff(
            lower(icb.account_owner_sub_region) is null,
            '(unknown)',
            lower(icb.account_owner_sub_region)
        ) as account_owner_sub_region

    from 
        {{ ref('int_cs_base') }} as icb
        inner join dim_date as dd
            on icb.reporting_date = dd.date

    where 
        icb.organization_id is not null
        and icb.csm_segment is not null
        and coalesce(lower(icb.account_csm_name), 'null') not in (
            'scaled pooled', 
            'csm team', 
            'null', 
            'support team', 
            'csm urgent assist'
        )
        and icb.cs_role in ('senior_csm', 'csm', 'associate_csm')
        and icb.is_csm_currently_active
),

organization_contracts_monthly as (
    select
        date_trunc(month, reporting_date) as reporting_month,
        try_cast(organization_id as numeric) as organization_id,
        sum(iff(primary_product_code = 'peo', contracts_active_daily, null)) as active_peo_contracts,
        sum(iff(primary_product_code = 'gp', contracts_active_daily, null)) as active_gp_contracts,
        sum(iff(primary_product_code = 'usp', contracts_active_daily, null)) as active_usp_contracts,
        sum(iff(primary_product_code = 'eor', contracts_active_daily, null)) as active_eor_contracts,
        sum(iff(primary_product_code in ('ic', 'cor'), contracts_active_daily, null)) as active_ic_contracts

    from {{ ref('int_organization_contracts_daily') }}

    group by all
),

organization_monthly as (
    select
        icbm.reporting_month,
        icbm.account_id,
        icbm.organization_id,
        icbm.client_csm_segment,
        icbm.client_ts_segment,
        icbm.client_revenue_segment,
        icbm.is_scale,
        icbm.account_csm_id as csm_id,
        icbm.csm_name,
        icbm.csm_email,
        icbm.csm_manager_name,
        icbm.account_owner_region,
        icbm.account_owner_sub_region,
        icbm.csm_job_title_adjusted,
        icbm.csm_job_title_client_revenue_segment,
        case
            when ocm.active_peo_contracts > 0 then 'peo'
            when ocm.active_gp_contracts > 0 then 'gp'
            when ocm.active_usp_contracts > 0 then 'usp'
            when ocm.active_eor_contracts > 0 then 'eor'
            when ocm.active_ic_contracts > 0 then 'ic'
            else '(other)'
        end as most_demanding_product

    from
        int_cs_base_monthly as icbm
        inner join {{ ref('base_organization') }} as bo
            on icbm.organization_id = bo.organization_id
        inner join organization_contracts_monthly as ocm
            on
                icbm.reporting_month = ocm.reporting_month
                and icbm.organization_id = ocm.organization_id

    where
        icbm.account_csm_id is not null
        -- We can only report on complete months due to the revenue calculations
        and icbm.reporting_month < date_trunc('month', current_date)

    group by all
),

aux_csm_main_region as (
    select
        reporting_month,
        csm_id,
        account_owner_region as csm_bob_region,
        account_owner_sub_region as csm_bob_sub_region,
        count(organization_id) as org_count

    from organization_monthly

    group by all

    qualify row_number() over (partition by csm_id, reporting_month order by org_count desc) = 1
),

aux_csm_bob_client_ts_segment as (
    select
        reporting_month,
        csm_id,
        client_ts_segment as csm_bob_client_ts_segment,
        count(organization_id) as org_count

    from organization_monthly

    group by all

    qualify row_number() over (partition by csm_id, reporting_month order by org_count desc) = 1
),

aux_csm_bob_peo_org_count as (
    select
        reporting_month,
        csm_id,
        count(organization_id) as org_count

    from organization_monthly

    where most_demanding_product = 'peo'

    group by all
),

revenue as (
    select
        reporting_month,
        try_cast(organization_id as numeric) as organization_id,
        sum(arr_usd) as arr_usd

    from {{ ref('int_organization_revenue_monthly') }}

    group by all
),

csm_daily_enriched as (
    select
        om.reporting_month,
        om.csm_id,
        om.csm_name,
        om.csm_email,
        acmr.csm_bob_region as csm_region_final,
        acmr.csm_bob_sub_region as csm_sub_region_final,
        om.csm_manager_name,
        om.csm_job_title_adjusted,
        om.csm_job_title_client_revenue_segment,
        acbcts.csm_bob_client_ts_segment,
        concat(
            acbcts.csm_bob_client_ts_segment,
            ' ',
            om.csm_job_title_client_revenue_segment
        ) as csm_client_csm_segment_final,
        ifnull(acbpoc.org_count, 0) >= 10 as has_ten_peo_orgs,
        --
        count(om.organization_id) as organization_count,
        count(case when not om.is_scale then om.organization_id end) as organization_count_excluding_scale,

        sum(pw.workload_weight) as organization_count_product_weight,
        sum(case when not om.is_scale then pw.workload_weight end) as organization_count_product_weight_excluding_scale,

        -- TO BE REPLACED WITH A LOOP?
        count(case when om.client_csm_segment = 'ent l1' then om.organization_id end) as organization_count_entl1,
        count(case when om.client_csm_segment = 'ent l2' then om.organization_id end) as organization_count_entl2,
        count(case when om.client_csm_segment = 'ent l3' then om.organization_id end) as organization_count_entl3,
        count(case when om.client_csm_segment = 'mm l1' then om.organization_id end) as organization_count_mml1,
        count(case when om.client_csm_segment = 'mm l2' then om.organization_id end) as organization_count_mml2,
        count(case when om.client_csm_segment = 'mm l3' then om.organization_id end) as organization_count_mml3,
        count(case when om.client_csm_segment = 'smb l1' then om.organization_id end) as organization_count_smbl1,
        count(case when om.client_csm_segment = 'smb l2' then om.organization_id end) as organization_count_smbl2,
        count(case when om.client_csm_segment = 'smb l3' then om.organization_id end) as organization_count_smbl3,
        count(case when not om.is_scale and om.client_csm_segment = 'ent l1' then om.organization_id end) 
        as organization_count_entl1_excluding_scale,
        count(case when not om.is_scale and om.client_csm_segment = 'ent l2' then om.organization_id end) 
        as organization_count_entl2_excluding_scale,
        count(case when not om.is_scale and om.client_csm_segment = 'ent l3' then om.organization_id end) 
        as organization_count_entl3_excluding_scale,
        count(case when not om.is_scale and om.client_csm_segment = 'mm l1' then om.organization_id end) 
        as organization_count_mml1_excluding_scale,
        count(case when not om.is_scale and om.client_csm_segment = 'mm l2' then om.organization_id end) 
        as organization_count_mml2_excluding_scale,
        count(case when not om.is_scale and om.client_csm_segment = 'mm l3' then om.organization_id end) 
        as organization_count_mml3_excluding_scale,
        count(case when not om.is_scale and om.client_csm_segment = 'smb l1' then om.organization_id end) 
        as organization_count_smbl1_excluding_scale,
        count(case when not om.is_scale and om.client_csm_segment = 'smb l2' then om.organization_id end) 
        as organization_count_smbl2_excluding_scale,
        count(case when not om.is_scale and om.client_csm_segment = 'smb l3' then om.organization_id end) 
        as organization_count_smbl3_excluding_scale,

        sum(r.arr_usd) as csm_book_size_usd,
        sum(case when not om.is_scale then r.arr_usd end) as csm_book_size_usd_excluding_scale

    from
        organization_monthly as om
        left join aux_csm_main_region as acmr
            on
                om.reporting_month = acmr.reporting_month
                and om.csm_id = acmr.csm_id
        left join aux_csm_bob_client_ts_segment as acbcts
            on
                om.reporting_month = acbcts.reporting_month
                and om.csm_id = acbcts.csm_id
        left join aux_csm_bob_peo_org_count as acbpoc
            on
                om.reporting_month = acbpoc.reporting_month
                and om.csm_id = acbpoc.csm_id
        left join product_weight as pw
            on 
                om.account_owner_region = pw.region
                and om.most_demanding_product = pw.product
        left join revenue as r
            on
                om.reporting_month = r.reporting_month
                and om.organization_id = r.organization_id

    group by all
),

calculation as (
    select
        cde.*,
        max(case when 
            cde.csm_client_csm_segment_final = t.segment
            and cde.has_ten_peo_orgs = t.has_ten_peo_orgs
            then t.max_logos
        end) as max_logos,
        max(case when 
            cde.csm_client_csm_segment_final = t.segment
            and cde.has_ten_peo_orgs = t.has_ten_peo_orgs
            then t.segment_weight
        end) as segment_weight,
        max(case when 
            cde.csm_client_csm_segment_final = t.segment
            and cde.has_ten_peo_orgs = t.has_ten_peo_orgs
            then t.ideal_book_size
        end) as ideal_book_size_usd,
        max(case when 
            t.segment = 'ent l1' 
            and not t.has_ten_peo_orgs
            then t.segment_weight 
        end) as entl1_weight,
        max(case when 
            t.segment = 'ent l2' 
            and not t.has_ten_peo_orgs
            then t.segment_weight 
        end) as entl2_weight,
        max(case when 
            t.segment = 'ent l3' 
            and not t.has_ten_peo_orgs
            then t.segment_weight 
        end) as entl3_weight,
        max(case when 
            t.segment = 'mm l1' 
            and not t.has_ten_peo_orgs
            then t.segment_weight 
        end) as mml1_weight,
        max(case when 
            t.segment = 'mm l2' 
            and not t.has_ten_peo_orgs
            then t.segment_weight 
        end) as mml2_weight,
        max(case when 
            t.segment = 'mm l3' 
            and not t.has_ten_peo_orgs
            then t.segment_weight 
        end) as mml3_weight,
        max(case when 
            t.segment = 'smb l1' 
            and not t.has_ten_peo_orgs
            then t.segment_weight 
        end) as smbl1_weight,
        max(case when 
            t.segment = 'smb l2' 
            and not t.has_ten_peo_orgs
            then t.segment_weight 
        end) as smbl2_weight,
        max(case when 
            t.segment = 'smb l3' 
            and not t.has_ten_peo_orgs
            then t.segment_weight 
        end) as smbl3_weight

    from
        csm_daily_enriched as cde
        left join thresholds as t
            on
                cde.csm_region_final = t.region

    group by all
),

final as (
    select
        -- IDs --
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'csm_id']) }} as unique_key,
        csm_id,

        -- Strings --
        csm_name,
        csm_email,
        csm_region_final,
        csm_sub_region_final,
        csm_manager_name,
        csm_job_title_adjusted,
        csm_job_title_client_revenue_segment,
        csm_bob_client_ts_segment,
        csm_client_csm_segment_final,

        -- Numeric --
        organization_count,
        organization_count_excluding_scale,
        organization_count_product_weight,
        organization_count_product_weight_excluding_scale,
        organization_count_entl1,
        organization_count_entl2,
        organization_count_entl3,
        organization_count_mml1,
        organization_count_mml2,
        organization_count_mml3,
        organization_count_smbl1,
        organization_count_smbl2,
        organization_count_smbl3,
        organization_count_entl1_excluding_scale,
        organization_count_entl2_excluding_scale,
        organization_count_entl3_excluding_scale,
        organization_count_mml1_excluding_scale,
        organization_count_mml2_excluding_scale,
        organization_count_mml3_excluding_scale,
        organization_count_smbl1_excluding_scale,
        organization_count_smbl2_excluding_scale,
        organization_count_smbl3_excluding_scale,
        csm_book_size_usd,
        csm_book_size_usd_excluding_scale,
        max_logos,
        segment_weight,
        ideal_book_size_usd,
        entl1_weight,
        entl2_weight,
        entl3_weight,
        mml1_weight,
        mml2_weight,
        mml3_weight,
        smbl1_weight,
        smbl2_weight,
        smbl3_weight,

        -- Booleans --
        has_ten_peo_orgs,

        -- Dates / Timestamps --
        reporting_month

    from calculation
)

select *

from final
