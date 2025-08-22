-- rpt_cs_headcount_planning.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['daily'],
) }}

with

/*---SEEDS---*/
thresholds as (
    select distinct
        region,
        iff(is_peo_csm, '(peo)', segment) as segment,
        max_logos,
        1 / max_logos as segment_weight

    from {{ ref('cs_workforce_management__thresholds') }}
),
/*-----------*/

cs_workforce_management_with_workloads as (
    select 
        *,
        
        -- Workloads
        count_organizations / nullif(max_logos, 0) as workload_org_count,
        count_organizations_product_weight / nullif(max_logos, 0) as workload_org_count_product_weight,
        (
            count_organizations_entl1 * entl1_weight +
            count_organizations_entl2 * entl2_weight +
            count_organizations_entl3 * entl3_weight +
            count_organizations_mml1 * mml1_weight +
            count_organizations_mml2 * mml2_weight +
            count_organizations_mml3 * mml3_weight +
            count_organizations_smbl1 * smbl1_weight +
            count_organizations_smbl2 * smbl2_weight +
            count_organizations_smbl3 * smbl3_weight
        ) as workload_org_count_segment_weight,
        csm_book_size_usd / nullif(ideal_book_size_usd, 0) as workload_arr,
        greatest(
            workload_org_count,
            workload_org_count_product_weight,
            workload_org_count_segment_weight,
            workload_arr
        ) as workload_worst_perspective,

        -- Workloads excluding Scale clients
        count_organizations_excluding_scale / nullif(max_logos, 0) as workload_org_count_excluding_scale,
        count_organizations_product_weight_excluding_scale / nullif(max_logos, 0) 
            as workload_org_count_product_weight_excluding_scale,
        (
            count_organizations_entl1_excluding_scale * entl1_weight +
            count_organizations_entl2_excluding_scale * entl2_weight +
            count_organizations_entl3_excluding_scale * entl3_weight +
            count_organizations_mml1_excluding_scale * mml1_weight +
            count_organizations_mml2_excluding_scale * mml2_weight +
            count_organizations_mml3_excluding_scale * mml3_weight +
            count_organizations_smbl1_excluding_scale * smbl1_weight +
            count_organizations_smbl2_excluding_scale * smbl2_weight +
            count_organizations_smbl3_excluding_scale * smbl3_weight
        ) as workload_org_count_segment_weight_excluding_scale,
        csm_book_size_usd_excluding_scale / nullif(ideal_book_size_usd, 0) as workload_arr_excluding_scale,
        greatest(
            workload_org_count_excluding_scale,
            workload_org_count_product_weight_excluding_scale,
            workload_org_count_segment_weight_excluding_scale,
            workload_arr_excluding_scale
        ) as workload_worst_perspective_excluding_scale,

    from {{ ref('cs_workforce_management') }}
),

int_cs_workforce_management as (
    select *

    from {{ ref('int_cs_workforce_management') }}
),

spine as (
    select
        reporting_date,
        csm_segment_final_with_peo,
        csm_region_final,
        is_last_available_reporting_date,

        count(csm_id) as count_csms,
        count(case when not is_csm_ramping_up then csm_id end) as count_csms_excluding_ramping_up,
        count(case when not is_long_term_pto then csm_id end) as count_csms_excluding_long_term_pto,
        count(case when 
            not is_csm_ramping_up
            and not is_csm_ramping_up
            then csm_id
        end) as count_csms_excluding_ramping_up_and_long_term_pto,

        avg(max_logos) as max_logos_per_csm,

        sum(max_logos) as max_logos_total,
        sum(case when not is_csm_ramping_up then max_logos end) as max_logos_total_excluding_ramping_up,
        sum(case when not is_long_term_pto then max_logos end) as max_logos_total_excluding_long_term_pto,
        sum(case when
            not is_csm_ramping_up
            and not is_long_term_pto
            then max_logos 
        end) as max_logos_total_excluding_ramping_up_and_long_term_pto,

        count(case when workload_org_count > 1 then csm_id end)
            as count_csms_over_capacity_org_count,
        count(case when workload_org_count_product_weight > 1 then csm_id end)
            as count_csms_over_capacity_org_count_product_weight,
        count(case when workload_org_count_segment_weight > 1 then csm_id end)
            as count_csms_over_capacity_org_count_segment_weight,
        count(case when workload_arr > 1 then csm_id end)
            as count_csms_over_capacity_arr,
        count(case when workload_worst_perspective > 1 then csm_id end)
            as count_csms_over_capacity_worst_perspective,

        count(case when workload_org_count_excluding_scale > 1 then csm_id end)
            as count_csms_over_capacity_org_count_excluding_scale,
        count(case when workload_org_count_product_weight_excluding_scale > 1 then csm_id end)
            as count_csms_over_capacity_org_count_product_weight_excluding_scale,
        count(case when workload_org_count_segment_weight_excluding_scale > 1 then csm_id end)
            as count_csms_over_capacity_org_count_segment_weight_excluding_scale,
        count(case when workload_arr_excluding_scale > 1 then csm_id end)
            as count_csms_over_capacity_arr_excluding_scale,
        count(case when workload_worst_perspective_excluding_scale > 1 then csm_id end)
            as count_csms_over_capacity_worst_perspective_excluding_scale

    from cs_workforce_management_with_workloads

    group by all
),

count_organizations as (
    select
        icwm.reporting_date,
        iff(
            icwm.most_demanding_product = 'peo',
            '(peo)',
            icwm.client_csm_segment
        ) as client_csm_segment_final_with_peo,
        icwm.account_owner_region,
        icwm.is_last_available_reporting_date,
        
        -- Fallback in case the segment doesn't exist in the spine (no CSMs assigned to the segment)
        t.max_logos as max_logos_per_csm_fallback,

        count(icwm.organization_id) as count_organizations,
        count(case when not icwm.is_scale then icwm.organization_id end) as count_organizations_excluding_scale,

        sum(icwm.workload_weight) as count_organizations_product_weight,
        sum(case when not icwm.is_scale then icwm.workload_weight end) as count_organizations_product_weight_excluding_scale,

    from 
        int_cs_workforce_management as icwm
        left join thresholds as t
            on
                client_csm_segment_final_with_peo = t.segment
                and icwm.account_owner_region = t.region

    group by all
),

csms_and_organizations as (
    select distinct
        coalesce(s.reporting_date, co.reporting_date) as reporting_date,
        coalesce(s.csm_segment_final_with_peo, co.client_csm_segment_final_with_peo) as csm_segment_final_with_peo,
        coalesce(s.csm_region_final, co.account_owner_region) as csm_region_final,
        coalesce(s.is_last_available_reporting_date, co.is_last_available_reporting_date) as is_last_available_reporting_date,

        s.count_csms,
        s.count_csms_excluding_ramping_up,
        s.count_csms_excluding_long_term_pto,
        s.count_csms_excluding_ramping_up_and_long_term_pto,

        coalesce(s.max_logos_per_csm, co.max_logos_per_csm_fallback) as max_logos_per_csm,
        
        s.max_logos_total,
        s.max_logos_total_excluding_ramping_up,
        s.max_logos_total_excluding_long_term_pto,
        s.max_logos_total_excluding_ramping_up_and_long_term_pto,
        
        s.count_csms_over_capacity_org_count,
        s.count_csms_over_capacity_org_count_product_weight,
        s.count_csms_over_capacity_org_count_segment_weight,
        s.count_csms_over_capacity_arr,
        s.count_csms_over_capacity_worst_perspective,
        s.count_csms_over_capacity_org_count_excluding_scale,
        s.count_csms_over_capacity_org_count_product_weight_excluding_scale,
        s.count_csms_over_capacity_org_count_segment_weight_excluding_scale,
        s.count_csms_over_capacity_arr_excluding_scale,
        s.count_csms_over_capacity_worst_perspective_excluding_scale,

        co.count_organizations,
        co.count_organizations_excluding_scale,
        co.count_organizations_product_weight,
        co.count_organizations_product_weight_excluding_scale

    from
        spine as s
        -- A full join must be applied so we can account for all the orgs attributed to the '(unknown)' account_owner_region
        -- (organizations with an originally null account_owner_region in int_cs_base)
        -- since there's most likely no CSM assigned to csm_region_final = '(unknown)'
        full join count_organizations as co
            on
                s.reporting_date = co.reporting_date
                and s.csm_segment_final_with_peo = co.client_csm_segment_final_with_peo
                and s.csm_region_final = co.account_owner_region
),

final as (
    select
        -- IDs --
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'csm_segment_final_with_peo', 'csm_region_final']) }} as unique_key,

        -- Strings --
        csm_segment_final_with_peo,
        csm_region_final,

        -- Numeric --
        count_csms,
        count_csms_excluding_ramping_up,
        count_csms_excluding_long_term_pto,
        count_csms_excluding_ramping_up_and_long_term_pto,
        max_logos_per_csm,
        max_logos_total,
        max_logos_total_excluding_ramping_up,
        max_logos_total_excluding_long_term_pto,
        max_logos_total_excluding_ramping_up_and_long_term_pto,
        count_csms_over_capacity_org_count,
        count_csms_over_capacity_org_count_product_weight,
        count_csms_over_capacity_org_count_segment_weight,
        count_csms_over_capacity_arr,
        count_csms_over_capacity_worst_perspective,
        count_csms_over_capacity_org_count_excluding_scale,
        count_csms_over_capacity_org_count_product_weight_excluding_scale,
        count_csms_over_capacity_org_count_segment_weight_excluding_scale,
        count_csms_over_capacity_arr_excluding_scale,
        count_csms_over_capacity_worst_perspective_excluding_scale,
        count_organizations,
        count_organizations_excluding_scale,
        count_organizations_product_weight,
        count_organizations_product_weight_excluding_scale,

        -- Booleans --
        is_last_available_reporting_date,

        -- Dates / Timestamps --
        reporting_date

    from csms_and_organizations
)

select *

from final