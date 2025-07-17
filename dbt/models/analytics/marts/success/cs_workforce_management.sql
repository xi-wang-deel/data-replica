-- cs_workforce_management.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with segment_by_month as (
    select
        account_id,
        partition_date,
        date_trunc('month', partition_date) as reporting_month,
        organization_id,
        account_csm_id,
        last_value(expected_csm_client_segment ignore nulls)
            over (
                partition by account_id
                order by partition_date
                rows between unbounded preceding and unbounded following
            ) as expected_csm_client_segment_filled,
        last_value(account_csm_id ignore nulls)
            over (
                partition by account_id
                order by partition_date
                rows between unbounded preceding and unbounded following
            ) as account_csm_id_filled
    from {{ ref('int_salesforce_accounts_daily') }}
    qualify row_number() over (
        partition by account_id, date_trunc('month', partition_date)
        order by partition_date desc
    ) = 1
),

int_salesforce_accounts_monthly as (
    select
        date_trunc('month', isad.partition_date) as reporting_month,
        isad.partition_date as reporting_date,
        isad.account_id,
        isad.organization_id,
        sbm.account_csm_id_filled as account_csm_id,
        sbm.expected_csm_client_segment_filled as expected_csm_client_segment
    from {{ ref('int_salesforce_accounts_daily') }} as isad
        inner join {{ ref('dim_date') }} as dd
            on
                isad.partition_date = dd.date
                and dd.is_month_last_day_or_now = 1
        left join segment_by_month as sbm
            on
                isad.account_id = sbm.account_id
                and date_trunc('month', isad.partition_date) = sbm.reporting_month
),

job_titles as (
    select
        lower(hp.work_email) as csm_work_email,
        iet.employment_term_effective_date::date as title_valid_from,
        coalesce(dateadd(day, -1, lead(title_valid_from) over (partition by csm_work_email order by title_valid_from asc)), current_date)
            as title_valid_until_or_today,
        lower(iet.job_title) as csm_job_title,
        case
            when csm_job_title like '%head%' then 'head of cs'
            when csm_job_title like '%associate%director%' then 'associate cs director'
            when csm_job_title like '%director%' then 'cs director'
            when csm_job_title like '%lead%' then 'cs lead'
            when csm_job_title like '%advocate%' then 'cs advocate'
            when csm_job_title like '%consultant%' then 'cs consultant'
            when csm_job_title like 'senior manager,%' then 'senior cs manager'
            when csm_job_title like 'manager,%' then 'cs manager'
            when csm_job_title like '%senior%customer%success%manager%' then 'senior csm'
            when
                (csm_job_title like '%associate%customer%success%manager%' or csm_job_title like '%customer%success%associate%')
                then 'associate csm'
            when csm_job_title like '%customer%success%manager%' then 'csm'
            else 'other'
        end as csm_job_title_adjusted,
        iff(csm_job_title_adjusted in ('senior csm', 'csm', 'associate csm'), csm_job_title_adjusted, 'senior csm')
            as csm_engagement_score_target_level

    from
        {{ ref('int_employment_terms') }} as iet
        inner join {{ ref('stg_deel_public__hris_profiles') }} as hp
            on iet.hris_profile_id = hp.hris_profile_id

    where
        iet.organization_id = '3536'
        and lower(iet.job_title) like '%customer%success%'
        and hp.work_email is not null
),

organization_monthly as (
    select
        iocm.reporting_month,
        isam.account_id,
        isam.organization_id,
        lower(bo.name) as organization_name,
        ch.csm_segment,
        isam.expected_csm_client_segment,
        isam.account_csm_id as csm_id,
        sud.name as csm_name,
        lower(sud.email) as csm_email,
        lower(sud.region) as csm_region,
        lower(sud.sub_region) as csm_sub_region,
        sud.manager_name as csm_manager_name,
        lower(bo.account_owner_region) as account_owner_region,
        lower(bo.account_owner_sub_region) as account_owner_sub_region,
        jt.csm_job_title,
        jt.csm_job_title_adjusted,
        sum(iocm.active_peo_contracts) as count_peo_contracts_active,
        sum(iocm.active_gp_contracts) as count_gp_contracts_active,
        sum(iocm.active_eor_contracts) as count_eor_contracts_active,
        sum(iocm.active_ic_contracts) as count_ic_contracts_active,
        sum(iocm.active_shield_contracts) as count_shielded_contracts_active

    from
        {{ ref('int_organization_contracts_monthly') }} as iocm
        inner join {{ ref('base_organization') }} as bo
            on try_cast(iocm.organization_id as numeric) = bo.organization_id
        inner join int_salesforce_accounts_monthly as isam
            on
                iocm.reporting_month = isam.reporting_month
                and bo.account_id = isam.account_id
        left join {{ ref('int_gs_company_history') }} as ch
            on
                isam.reporting_date = ch.partition_date
                and isam.organization_id = ch.organization_id
                and ch.csm_segment in ('ent l1', 'ent l2', 'ent l3', 'mm l1', 'mm l2', 'mm l3', 'smb l1', 'smb l2', 'smb l3')
        left join {{ ref('salesforce_users_daily') }} as sud
            on
                isam.reporting_date = sud.partition_date
                and isam.account_csm_id = sud.user_id
                and sud.is_currently_active
                and not sud.is_manager
                and coalesce(lower(sud.name), 'null') not in ('scaled pooled', 'csm team', 'null', 'support team', 'csm urgent assist')
        left join job_titles as jt
            on
                isam.reporting_date between jt.title_valid_from and jt.title_valid_until_or_today
                and lower(sud.email) = jt.csm_work_email

    where
        isam.account_csm_id is not null
        -- we can only report on complete months due to the revenue calculations
        and iocm.reporting_month < date_trunc('month', current_date)

    group by all
),

aux_csm_main_region as (
    select
        reporting_month,
        csm_id,
        account_owner_region as csm_main_region,
        account_owner_sub_region as csm_main_sub_region,
        count(distinct organization_id) as org_count_per_sub_region

    from
        organization_monthly

    group by all

    qualify
        row_number() over (partition by csm_id, reporting_month order by org_count_per_sub_region desc) = 1
),

aux_csm_main_segment as (
    select
        reporting_month,
        csm_id,
        csm_segment as csm_main_segment,
        count(distinct organization_id) as org_count_per_segment

    from
        organization_monthly

    group by all

    qualify
        row_number() over (partition by csm_id, reporting_month order by org_count_per_segment desc) = 1
),

aux_expected_csm_segment as (
    select
        reporting_month,
        csm_id,
        expected_csm_client_segment,
        count(distinct organization_id) as org_count_per_expected_segment
    from organization_monthly
    where expected_csm_client_segment is not null
    group by 1, 2, 3
    qualify row_number() over (
        partition by csm_id, reporting_month
        order by org_count_per_expected_segment desc
    ) = 1
),

product_weight as (
    select *

    from
        {{ ref('cs_workforce_management__product_weight') }}
),

aux_csm_product_factor as (
    select
        om.reporting_month,
        om.csm_id,
        -- For each organization, we only apply the strongest weight:
        sum(
            case
                when
                    pw.product = 'peo'
                    -- if PEO exists, then PEO;
                    and coalesce(om.count_peo_contracts_active, 0) > 0
                    then pw.workload_weight
                else 0
            end
        ) as peo_weight,
        sum(
            case
                when
                    pw.product = 'gp'
                    -- if PEO doesn't exist, GP exists, then GP;
                    and coalesce(om.count_peo_contracts_active, 0) = 0
                    and coalesce(om.count_gp_contracts_active, 0) > 0
                    then pw.workload_weight
                else 0
            end
        ) as gp_weight,
        sum(
            case
                when
                    pw.product = 'eor'
                    -- if PEO doesn't exist, GP doesn't exist, EOR exists, then EOR;
                    and coalesce(om.count_peo_contracts_active, 0) = 0
                    and coalesce(om.count_gp_contracts_active, 0) = 0
                    and coalesce(om.count_eor_contracts_active, 0) > 0
                    then pw.workload_weight
                else 0
            end
        ) as eor_weight,
        sum(
            case
                when
                    pw.product = 'ic'
                    -- if PEO doesn't exist, GP doesn't exist, EOR doesn't exist, IC exists, then IC;
                    and coalesce(om.count_peo_contracts_active, 0) = 0
                    and coalesce(om.count_gp_contracts_active, 0) = 0
                    and coalesce(om.count_eor_contracts_active, 0) = 0
                    and coalesce(om.count_ic_contracts_active, 0) > 0
                    then pw.workload_weight
                else 0
            end
        ) as ic_weight,
        sum(
            case
                when
                    pw.product = 'cor'
                    -- if PEO doesn't exist, GP doesn't exist, EOR doesn't exist, IC doesn't exist, COR exists, then COR;
                    and coalesce(om.count_peo_contracts_active, 0) = 0
                    and coalesce(om.count_gp_contracts_active, 0) = 0
                    and coalesce(om.count_eor_contracts_active, 0) = 0
                    and coalesce(om.count_ic_contracts_active, 0) = 0
                    and coalesce(om.count_shielded_contracts_active, 0) > 0
                    then pw.workload_weight
                else 0
            end
        ) as shd_weight,
        peo_weight + gp_weight + eor_weight + ic_weight + shd_weight as csm_product_factor

    from
        organization_monthly as om
        left join product_weight as pw
            on pw.product in ('peo', 'gp', 'eor', 'ic', 'cor')

    group by all
),

revenue as (
    select
        reporting_month,
        try_cast(organization_id as numeric) as organization_id,
        sum(arr_usd) as arr_usd

    from
        {{ ref('int_organization_revenue_monthly') }}

    group by all
),

revenue_outliers_iqr_manager_level as (
    select
        r.reporting_month,
        om.csm_manager_name,
        percentile_cont(0.25) within group (order by r.arr_usd) as q1,
        percentile_cont(0.75) within group (order by r.arr_usd) as q3

    from
        revenue as r
        left join organization_monthly as om
            on
                r.reporting_month = om.reporting_month
                and r.organization_id = om.organization_id

    group by
        1,
        2
),

csm_daily_enriched as (
    select
        om.reporting_month,
        om.csm_id,
        om.csm_name,
        om.csm_email,
        coalesce(acmr.csm_main_region, om.csm_region) as csm_region_final,
        coalesce(acmr.csm_main_sub_region, om.csm_sub_region) as csm_sub_region_final,
        om.csm_manager_name,
        om.csm_job_title,
        om.csm_job_title_adjusted,
        acms.csm_main_segment,
        aecs.expected_csm_client_segment,
        case
            when csm_sub_region_final = 'nam' then acms.csm_main_segment
            else right(acms.csm_main_segment, 2)
        end as csm_main_segment_adjusted,
        acpf.csm_product_factor,
        count(distinct om.organization_id) as organization_count,
        count(
            distinct
            case
                when r.arr_usd between roi.q1 - 1.5 * (roi.q3 - roi.q1) and roi.q3 + 1.5 * (roi.q3 - roi.q1)
                    then om.organization_id
            end
        ) as organization_count_excluding_outliers,
        sum(r.arr_usd) as csm_book_size_usd,
        sum(
            case
                when r.arr_usd between roi.q1 - 1.5 * (roi.q3 - roi.q1) and roi.q3 + 1.5 * (roi.q3 - roi.q1)
                    then r.arr_usd
            end
        ) as csm_book_size_usd_excluding_outliers

    from
        organization_monthly as om
        left join aux_csm_main_region as acmr
            on
                om.reporting_month = acmr.reporting_month
                and om.csm_id = acmr.csm_id
        left join aux_csm_main_segment as acms
            on
                om.reporting_month = acms.reporting_month
                and om.csm_id = acms.csm_id
        left join aux_expected_csm_segment as aecs
            on
                om.reporting_month = aecs.reporting_month
                and om.csm_id = aecs.csm_id
        left join aux_csm_product_factor as acpf
            on
                om.reporting_month = acpf.reporting_month
                and om.csm_id = acpf.csm_id
        left join revenue as r
            on
                om.reporting_month = r.reporting_month
                and om.organization_id = r.organization_id
        left join revenue_outliers_iqr_manager_level as roi
            on
                om.reporting_month = roi.reporting_month
                and om.csm_manager_name = roi.csm_manager_name

    group by all
),

thresholds as (
    ----- Need distinct here due to the structure of the seed
    select
        region,
        sub_region,
        segment,
        max_logos,
        segment_weight,
        ideal_book_size as ideal_book_size_usd,
        pushing_book_size as pushing_book_size_usd,
        extreme_book_size as extreme_book_size_usd

    from
        {{ ref('cs_workforce_management__thresholds') }}
),

calculation as (
    select
        cde.*,
        t.segment_weight,
        t.ideal_book_size_usd,
        t.pushing_book_size_usd,
        t.extreme_book_size_usd

    from
        csm_daily_enriched as cde
        left join thresholds as t
            on
                cde.csm_region_final = t.region
                and cde.csm_sub_region_final = t.sub_region
                and cde.csm_main_segment = t.segment
),

final as (
    select
        -- IDs --
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'csm_id']) }} as unique_key,
        csm_id,
        -- Strings --
        csm_name,
        csm_email,
        iff(csm_region_final = 'brazil', 'ams', csm_region_final) as csm_region_final,
        csm_sub_region_final,
        csm_manager_name,
        csm_job_title,
        csm_job_title_adjusted,
        csm_main_segment,
        expected_csm_client_segment,
        csm_main_segment_adjusted,
        -- Numeric --
        organization_count,
        organization_count_excluding_outliers,
        csm_product_factor,
        csm_book_size_usd,
        csm_book_size_usd_excluding_outliers,
        segment_weight,
        ideal_book_size_usd,
        pushing_book_size_usd,
        extreme_book_size_usd,
        -- Dates / Timestamps --
        reporting_month
    from calculation
)

select *
from final
