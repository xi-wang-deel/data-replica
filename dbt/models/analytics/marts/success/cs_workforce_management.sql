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

csm_segment_override as (
    select *

    from {{ ref('cs_workforce_management__csm_segment_override') }}
),
/*-------------*/

int_cs_base_enhanced as (
    select
        icb.reporting_date,
        date_trunc(month, dateadd(month, -1, icb.reporting_date)) as last_complete_month,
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
        datediff(
            day,
            -- If the CSM's start date is not available, we assume they aren't ramping up
            coalesce(icb.csm_start_date, '1900-01-01'),
            icb.reporting_date
        ) <= 45 as is_csm_ramping_up,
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
        and icb.reporting_date <= coalesce(icb.csm_actual_end_date, '9999-12-31')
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

organization_enhanced as (
    select
        icbe.reporting_date,
        icbe.last_complete_month,
        icbe.account_id,
        icbe.organization_id,
        icbe.client_csm_segment,
        icbe.client_ts_segment,
        icbe.client_revenue_segment,
        icbe.is_scale,
        icbe.account_csm_id as csm_id,
        icbe.csm_name,
        icbe.csm_email,
        icbe.csm_manager_name,
        icbe.account_owner_region,
        icbe.account_owner_sub_region,
        icbe.csm_job_title_adjusted,
        icbe.csm_job_title_client_revenue_segment,
        icbe.is_csm_ramping_up,
        case
            when ocm.active_peo_contracts > 0 then 'peo'
            when ocm.active_gp_contracts > 0 then 'gp'
            when ocm.active_usp_contracts > 0 then 'usp'
            when ocm.active_eor_contracts > 0 then 'eor'
            when ocm.active_ic_contracts > 0 then 'ic'
            else '(other)'
        end as most_demanding_product

    from
        int_cs_base_enhanced as icbe
        inner join organization_contracts_monthly as ocm
            on
                icbe.last_complete_month = ocm.reporting_month
                and icbe.organization_id = ocm.organization_id

    where icbe.account_csm_id is not null

    group by all
),

aux_csm_main_region as (
    select
        reporting_date,
        csm_id,
        account_owner_region as csm_bob_region,
        account_owner_sub_region as csm_bob_sub_region,
        count(organization_id) as org_count

    from organization_enhanced

    group by all

    qualify row_number() over (partition by csm_id, reporting_date order by org_count desc) = 1
),

aux_csm_bob_client_ts_segment as (
    select
        reporting_date,
        csm_id,
        client_ts_segment as csm_bob_client_ts_segment,
        count(organization_id) as org_count

    from organization_enhanced

    group by all

    qualify row_number() over (partition by csm_id, reporting_date order by org_count desc) = 1
),

aux_csm_bob_peo_org_count as (
    select
        reporting_date,
        csm_id,
        count(organization_id) as org_count

    from organization_enhanced

    where most_demanding_product = 'peo'

    group by all
),

aux_last_available_reporting_date as (
    select max(reporting_date) as max_reporting_date

    from organization_enhanced
),

revenue as (
    select
        reporting_month,
        try_cast(organization_id as numeric) as organization_id,
        sum(arr_usd) as arr_usd

    from {{ ref('int_organization_revenue_monthly') }}

    group by all
),

activities as (
    select
        sf_owner_id,
        created_date,
        sum(duration_in_mins) as total_minutes_called,
        count(activity_id) as total_calls
    from {{ ref('int_gainsight_activity_timeline') }}
    where type_name in ('Call', 'Meeting')
    group by 1, 2
),

csm_daily_enriched as (
    select
        oe.reporting_date,
        oe.csm_id,
        oe.csm_name,
        oe.csm_email,
        acmr.csm_bob_region as csm_region_final,
        acmr.csm_bob_sub_region as csm_sub_region_final,
        oe.csm_manager_name,
        oe.csm_job_title_adjusted,
        oe.csm_job_title_client_revenue_segment,
        acbcts.csm_bob_client_ts_segment,
        concat(
            acbcts.csm_bob_client_ts_segment,
            ' ',
            oe.csm_job_title_client_revenue_segment
        ) as csm_segment_final_,
        oe.is_csm_ramping_up,
        act.total_minutes_called,
        act.total_calls,
        coalesce(acbpoc.org_count, 0) >= 10 as is_peo_csm_,
        count(oe.organization_id) as organization_count,
        count(case when not oe.is_scale then oe.organization_id end) as organization_count_excluding_scale,

        sum(pw.workload_weight) as organization_count_product_weight,
        sum(case when not oe.is_scale then pw.workload_weight end) as organization_count_product_weight_excluding_scale,

        -- TO BE REPLACED WITH A LOOP?
        count(case when oe.client_csm_segment = 'ent l1' then oe.organization_id end) as organization_count_entl1,
        count(case when oe.client_csm_segment = 'ent l2' then oe.organization_id end) as organization_count_entl2,
        count(case when oe.client_csm_segment = 'ent l3' then oe.organization_id end) as organization_count_entl3,
        count(case when oe.client_csm_segment = 'mm l1' then oe.organization_id end) as organization_count_mml1,
        count(case when oe.client_csm_segment = 'mm l2' then oe.organization_id end) as organization_count_mml2,
        count(case when oe.client_csm_segment = 'mm l3' then oe.organization_id end) as organization_count_mml3,
        count(case when oe.client_csm_segment = 'smb l1' then oe.organization_id end) as organization_count_smbl1,
        count(case when oe.client_csm_segment = 'smb l2' then oe.organization_id end) as organization_count_smbl2,
        count(case when oe.client_csm_segment = 'smb l3' then oe.organization_id end) as organization_count_smbl3,
        count(case when not oe.is_scale and oe.client_csm_segment = 'ent l1' then oe.organization_id end)
            as organization_count_entl1_excluding_scale,
        count(case when not oe.is_scale and oe.client_csm_segment = 'ent l2' then oe.organization_id end)
            as organization_count_entl2_excluding_scale,
        count(case when not oe.is_scale and oe.client_csm_segment = 'ent l3' then oe.organization_id end)
            as organization_count_entl3_excluding_scale,
        count(case when not oe.is_scale and oe.client_csm_segment = 'mm l1' then oe.organization_id end)
            as organization_count_mml1_excluding_scale,
        count(case when not oe.is_scale and oe.client_csm_segment = 'mm l2' then oe.organization_id end)
            as organization_count_mml2_excluding_scale,
        count(case when not oe.is_scale and oe.client_csm_segment = 'mm l3' then oe.organization_id end)
            as organization_count_mml3_excluding_scale,
        count(case when not oe.is_scale and oe.client_csm_segment = 'smb l1' then oe.organization_id end)
            as organization_count_smbl1_excluding_scale,
        count(case when not oe.is_scale and oe.client_csm_segment = 'smb l2' then oe.organization_id end)
            as organization_count_smbl2_excluding_scale,
        count(case when not oe.is_scale and oe.client_csm_segment = 'smb l3' then oe.organization_id end)
            as organization_count_smbl3_excluding_scale,

        sum(r.arr_usd) as csm_book_size_usd,
        sum(case when not oe.is_scale then r.arr_usd end) as csm_book_size_usd_excluding_scale,

        alard.max_reporting_date is not null as is_last_available_reporting_date

    from
        organization_enhanced as oe
        left join aux_csm_main_region as acmr
            on
                oe.reporting_date = acmr.reporting_date
                and oe.csm_id = acmr.csm_id
        left join aux_csm_bob_client_ts_segment as acbcts
            on
                oe.reporting_date = acbcts.reporting_date
                and oe.csm_id = acbcts.csm_id
        left join aux_csm_bob_peo_org_count as acbpoc
            on
                oe.reporting_date = acbpoc.reporting_date
                and oe.csm_id = acbpoc.csm_id
        left join aux_last_available_reporting_date as alard
            on
                oe.reporting_date = alard.max_reporting_date
        left join product_weight as pw
            on
                oe.account_owner_region = pw.region
                and oe.most_demanding_product = pw.product
        left join revenue as r
            on
                oe.last_complete_month = r.reporting_month
                and oe.organization_id = r.organization_id
        left join activities as act
            on
                oe.reporting_date = act.created_date
                and oe.csm_id = act.sf_owner_id

    group by all
),

cde_segment_override as (
    select
        cde.* exclude (csm_segment_final_, is_peo_csm_),
        -- Segment overrides prevail over both csm_segment_final and csm_segment_final_with_peo
        coalesce(
            cso.csm_segment_override,
            cde.csm_segment_final_
        ) as csm_segment_final,
        coalesce(
            cso.is_peo_csm_override,
            cde.is_peo_csm_
        ) as is_peo_csm,
        iff(
            is_peo_csm,
            '(peo)',
            csm_segment_final
        ) as csm_segment_final_with_peo,
        cso.csm_id is not null as is_csm_segment_overridden

    from
        csm_daily_enriched as cde
        left join csm_segment_override as cso
            on
                cde.csm_id = cso.csm_id
),

calculation as (
    select
        cdeso.*,
        max(case
            when
                cdeso.csm_segment_final = t.segment
                and cdeso.is_peo_csm = t.is_peo_csm
                then t.max_logos
        end) as max_logos,
        max(case
            when
                cdeso.csm_segment_final = t.segment
                and cdeso.is_peo_csm = t.is_peo_csm
                then t.segment_weight
        end) as segment_weight,
        max(case
            when
                cdeso.csm_segment_final = t.segment
                and cdeso.is_peo_csm = t.is_peo_csm
                then t.ideal_book_size
        end) as ideal_book_size_usd,
        max(case
            when
                t.segment = 'ent l1'
                and cdeso.is_peo_csm = t.is_peo_csm
                then t.segment_weight
        end) as entl1_weight,
        max(case
            when
                t.segment = 'ent l2'
                and cdeso.is_peo_csm = t.is_peo_csm
                then t.segment_weight
        end) as entl2_weight,
        max(case
            when
                t.segment = 'ent l3'
                and cdeso.is_peo_csm = t.is_peo_csm
                then t.segment_weight
        end) as entl3_weight,
        max(case
            when
                t.segment = 'mm l1'
                and cdeso.is_peo_csm = t.is_peo_csm
                then t.segment_weight
        end) as mml1_weight,
        max(case
            when
                t.segment = 'mm l2'
                and cdeso.is_peo_csm = t.is_peo_csm
                then t.segment_weight
        end) as mml2_weight,
        max(case
            when
                t.segment = 'mm l3'
                and cdeso.is_peo_csm = t.is_peo_csm
                then t.segment_weight
        end) as mml3_weight,
        max(case
            when
                t.segment = 'smb l1'
                and cdeso.is_peo_csm = t.is_peo_csm
                then t.segment_weight
        end) as smbl1_weight,
        max(case
            when
                t.segment = 'smb l2'
                and cdeso.is_peo_csm = t.is_peo_csm
                then t.segment_weight
        end) as smbl2_weight,
        max(case
            when
                t.segment = 'smb l3'
                and cdeso.is_peo_csm = t.is_peo_csm
                then t.segment_weight
        end) as smbl3_weight

    from
        cde_segment_override as cdeso
        left join thresholds as t
            on
                cdeso.csm_region_final = t.region

    group by all
),

final as (
    select
        -- IDs --
        {{ dbt_utils.generate_surrogate_key(['c.reporting_date', 'c.csm_id']) }} as unique_key,
        c.csm_id,

        -- Strings --
        c.csm_name,
        c.csm_email,
        c.csm_region_final,
        c.csm_sub_region_final,
        c.csm_manager_name,
        c.csm_job_title_adjusted,
        c.csm_job_title_client_revenue_segment,
        c.csm_bob_client_ts_segment,
        c.csm_segment_final,
        c.csm_segment_final_with_peo,

        -- Numeric --
        c.organization_count,
        c.organization_count_excluding_scale,
        c.organization_count_product_weight,
        c.organization_count_product_weight_excluding_scale,
        c.organization_count_entl1,
        c.organization_count_entl2,
        c.organization_count_entl3,
        c.organization_count_mml1,
        c.organization_count_mml2,
        c.organization_count_mml3,
        c.organization_count_smbl1,
        c.organization_count_smbl2,
        c.organization_count_smbl3,
        c.organization_count_entl1_excluding_scale,
        c.organization_count_entl2_excluding_scale,
        c.organization_count_entl3_excluding_scale,
        c.organization_count_mml1_excluding_scale,
        c.organization_count_mml2_excluding_scale,
        c.organization_count_mml3_excluding_scale,
        c.organization_count_smbl1_excluding_scale,
        c.organization_count_smbl2_excluding_scale,
        c.organization_count_smbl3_excluding_scale,
        c.csm_book_size_usd,
        c.csm_book_size_usd_excluding_scale,
        c.max_logos,
        c.segment_weight,
        c.ideal_book_size_usd,
        c.entl1_weight,
        c.entl2_weight,
        c.entl3_weight,
        c.mml1_weight,
        c.mml2_weight,
        c.mml3_weight,
        c.smbl1_weight,
        c.smbl2_weight,
        c.smbl3_weight,
        c.total_minutes_called,
        c.total_calls,

        -- Booleans --
        c.is_csm_ramping_up,
        c.is_peo_csm,
        c.is_last_available_reporting_date,
        c.is_csm_segment_overridden,

        -- Dates / Timestamps --
        c.reporting_date

    from
        calculation as c
)

select *

from final
