-- int_cs_workforce_management.sql

{{ config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily'],
) }}

with

/*---SEEDS---*/
product_weight as (
    select *

    from {{ ref('cs_workforce_management__product_weight') }}
),

csm_segment_override as (
    select *

    from {{ ref('cs_workforce_management__csm_segment_override') }}
),
/*-----------*/

int_cs_base_enhanced as (
    select
        icb.reporting_date,
        date_trunc(month, dateadd(month, -1, icb.reporting_date)) as last_complete_month,
        icb.account_id,
        icb.organization_id,
        icb.account_csm_id as csm_id,
        icb.csm_segment as client_csm_segment,
        case
            when icb.csm_segment like '%ent%' then 'ent'
            when icb.csm_segment like '%mm%' then 'mm'
            when icb.csm_segment like '%smb%' then 'smb'
        end as client_ts_segment,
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
        icb.is_csm_ramping_up,
        iff(
            (
                lower(icb.account_csm_region) in ('ams')
                or icb.account_csm_region is null
            ),
            '(unknown)',
            lower(icb.account_csm_region)
        ) as csm_region,
        iff(
            lower(icb.account_csm_sub_region) is null,
            '(unknown)',
            lower(icb.account_csm_sub_region)
        ) as csm_sub_region,
        iff(
            (
                lower(icb.account_owner_region) in ('ams')
                or icb.account_owner_region is null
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
        and icb.account_csm_id is not null
        and icb.account_csm_name is not null
        and lower(icb.account_csm_name) not in (
            'scaled pooled',
            'csm team',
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

icbe_most_demanding_product as (
    select
        icbe.*,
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
),

aux_csm_main_region as (
    select
        reporting_date,
        csm_id,
        account_owner_region as csm_bob_region,
        account_owner_sub_region as csm_bob_sub_region,
        count(organization_id) as org_count

    from icbe_most_demanding_product

    group by all

    qualify row_number() over (partition by csm_id, reporting_date order by org_count desc) = 1
),

aux_csm_bob_client_ts_segment as (
    select
        reporting_date,
        csm_id,
        client_ts_segment as csm_bob_client_ts_segment,
        count(organization_id) as org_count

    from icbe_most_demanding_product

    group by all

    qualify row_number() over (partition by csm_id, reporting_date order by org_count desc) = 1
),

aux_csm_bob_peo_org_count as (
    select
        reporting_date,
        csm_id,
        count(organization_id) as org_count

    from icbe_most_demanding_product

    where most_demanding_product = 'peo'

    group by all
),

aux_last_available_reporting_date as (
    select max(reporting_date) as max_reporting_date

    from icbe_most_demanding_product
),

int_date as (
    select
        date
    
    from {{ ref('int_date') }}

    where
        -- Retrieve the last day of each month
        date < current_date
        and is_month_last_day_or_now
),

organization_enhanced as (
    select
        icbemdp.reporting_date,
        icbemdp.last_complete_month,
        icbemdp.account_id,
        icbemdp.organization_id,
        icbemdp.client_csm_segment,
        icbemdp.account_owner_region,
        icbemdp.account_owner_sub_region,
        icbemdp.is_scale,
        icbemdp.most_demanding_product,
        icbemdp.csm_id,
        icbemdp.csm_name,
        icbemdp.csm_email,
        icbemdp.csm_manager_name,
        icbemdp.csm_job_title_adjusted,
        icbemdp.csm_job_title_client_revenue_segment,
        icbemdp.is_csm_ramping_up,
        icbemdp.csm_region,
        icbemdp.csm_sub_region,
        acmr.csm_bob_region,
        acmr.csm_bob_sub_region,
        icbemdp.csm_region as csm_region_final,
        icbemdp.csm_sub_region as csm_sub_region_final,
        acbcts.csm_bob_client_ts_segment,
        concat(
            acbcts.csm_bob_client_ts_segment,
            ' ',
            icbemdp.csm_job_title_client_revenue_segment
        ) as csm_segment_final_,
        coalesce(acbpoc.org_count, 0) >= 10 as is_peo_csm_,
        alard.max_reporting_date is not null as is_last_available_reporting_date,
        (
            -- Last available reporting date in the current month
            alard.max_reporting_date is not null
            -- Last available reporting date in past months
            or id.date is not null
        ) as is_last_available_reporting_date_of_month

    from
        icbe_most_demanding_product as icbemdp
        left join aux_csm_main_region as acmr
            on
                icbemdp.reporting_date = acmr.reporting_date
                and icbemdp.csm_id = acmr.csm_id
        left join aux_csm_bob_client_ts_segment as acbcts
            on
                icbemdp.reporting_date = acbcts.reporting_date
                and icbemdp.csm_id = acbcts.csm_id
        left join aux_csm_bob_peo_org_count as acbpoc
            on
                icbemdp.reporting_date = acbpoc.reporting_date
                and icbemdp.csm_id = acbpoc.csm_id
        left join aux_last_available_reporting_date as alard
            on
                icbemdp.reporting_date = alard.max_reporting_date
        left join int_date as id
            on
                icbemdp.reporting_date = id.date
),

oe_segment_override as (
    select
        oe.* exclude (csm_segment_final_, is_peo_csm_),
        -- Segment overrides prevail over both csm_segment_final and csm_segment_final_with_peo
        coalesce(
            cso.csm_segment_override,
            oe.csm_segment_final_
        ) as csm_segment_final,
        coalesce(
            cso.is_peo_csm_override,
            oe.is_peo_csm_
        ) as is_peo_csm,
        iff(
            is_peo_csm,
            '(peo)',
            csm_segment_final
        ) as csm_segment_final_with_peo,
        (
            cso.csm_id is not null
            and cso.csm_segment_override is not null
            and cso.is_peo_csm_override is not null
        ) as is_csm_segment_overridden,
        (
            cso.csm_id is not null
            and cso.is_team_lead
        ) as is_csm_team_lead

    from
        organization_enhanced as oe
        left join csm_segment_override as cso
            on
                oe.csm_id = cso.csm_id
),

final as (
    select
        -- IDs --
        {{ dbt_utils.generate_surrogate_key(['oeso.reporting_date', 'oeso.organization_id']) }} as unique_key,
        oeso.account_id,
        oeso.organization_id,
        oeso.csm_id,

        -- Strings --
        -- If the account is in Scale, we allocate it to the CSM's segment 
        -- (a combination of CSM BoB Client TS Segment and CSM Job Title Client Revenue Segment)
        iff(
            oeso.is_scale,
            oeso.csm_segment_final,
            oeso.client_csm_segment
        ) as client_csm_segment,
        oeso.account_owner_region,
        oeso.account_owner_sub_region,
        oeso.most_demanding_product,
        oeso.csm_name,
        oeso.csm_email,
        oeso.csm_manager_name,
        oeso.csm_job_title_adjusted,
        oeso.csm_job_title_client_revenue_segment,
        oeso.csm_bob_client_ts_segment,
        oeso.csm_region,
        oeso.csm_sub_region,
        oeso.csm_bob_region,
        oeso.csm_bob_sub_region,
        oeso.csm_region_final,
        oeso.csm_sub_region_final,
        oeso.csm_segment_final,
        oeso.csm_segment_final_with_peo,

        -- Numeric --
        pw.workload_weight,

        -- Booleans --
        oeso.is_scale,
        oeso.is_csm_ramping_up,
        oeso.is_peo_csm,
        oeso.is_csm_segment_overridden,
        oeso.is_csm_team_lead,
        oeso.is_last_available_reporting_date,
        oeso.is_last_available_reporting_date_of_month,

        -- Dates / Timestamps --
        oeso.reporting_date,
        oeso.last_complete_month

    from 
        oe_segment_override as oeso
        left join product_weight as pw
            on
                oeso.account_owner_region = pw.region
                and oeso.most_demanding_product = pw.product
)

select *

from final