{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revops",
    tags = ["revenue"]
) }}

with crediting_window_start as (
    select
        fc.organization_id,
        min(iff(fc.contract_type = 'eor', fec.first_deposit_paid_at, fc.effective_date)) as crediting_window_start_at
    from
        {{ ref('fact_contracts') }} as fc
            left join {{ ref('fact_eor_contracts') }} as fec
            on fc.contract_id = fec.contract_id
    where fc.organization_id is not null
        and fc.contract_type not in ('commission', 'employee', 'shield_msa', 'unknown', 'global_payroll')
    group by 1
),

quotas_table as (
    select distinct
        user_id,
        region,
        sub_region,
        territory,
        segment,
        sales_leader,
        quota_cntry_l_1,
        quota_cntry_l_2,
        quota_mgr_l_1,
        quota_mgr_l_2,
        quota_mgr_l_3,
        manager,
        role,
        name,
        valid_from,
        valid_to
    from {{ ref('dim_sales_quotas') }}
    where
        user_id is not null
        and user_id != 'Not Found'
),

mrr as (
    select
        contract_id,
        sum(mrr_in_usd) as mrr
    from {{ ref('fact_revenues') }}
    where to_char(revenue_date, 'YYYY-MM') = to_char(current_date() - interval '1 month', 'YYYY-MM')
    group by 1
)

select
    fc.contract_id,
    fc.team_id,
    fc.is_shielded,
    fc.eor_team_id,
    case
        when fc.contract_type = 'eor'
            and eor.eor_type = 'deel'
            and (date_trunc('month',fec.exclusivity_end) <= date_trunc('month',fr.sales_revenue_date)
                or fec.exclusivity_end is null)
            then 'deel_eor'
        when fc.contract_type = 'eor'
            and eor.eor_type = 'partner'
            then 'partner_eor'
        when fc.contract_type = 'eor'
            and eor.eor_type = 'affiliate'
            then 'affiliate_eor'
        when fc.contract_type = 'eor'
            and date_trunc('month',fec.exclusivity_end) > date_trunc('month',fr.sales_revenue_date)
            then 'free_eor'
        when fc.contract_type = 'eor'
            and eor.eor_type = 'deel'
            then 'deel_eor'
       else fc.contract_type
    end as contract_type,
    case
        when fc.contract_type = 'eor'
            then 'eor'
        when dt.name like '%Deel Shield%' or dt.is_deel_shield = true
            then 'shield'
        when fc.contract_type in ('payg_milestones', 'milestones', 'ongoing_time_based', 'time_based', 'pay_as_you_go_time_based', 'payg_tasks')
            then 'contractor'
    end as contract_category,
    mrr.mrr as pricing_amount_usd,
    fc.effective_date,
    fc.client_signed_at,
    fc.contractor_signed_at,
    fc.status,
    fc.created_at as contract_created_at,
    fc.first_payment_at,

    fec.first_deposit_paid_at,

    dor.first_payment_date,
    dor.is_fake_org,
    dor.account_id,
    dor.name,
    dor.domain,
    dor.account_name,
    dor.billing_country_code,
    dor.legal_entity_country_code,
    dor.company_size_segment,
    dor.company_segment,
    dor.industry,
    dor.owner_id as current_org_owner_id,
    dor.account_owner,
    dor.csm_id,
    dor.csm,
    dor.cs_customer_tier,

    cws.crediting_window_start_at,

    fc.owner_id as contract_owner_id,
    dsu.name as contract_owner_name,
    dsu.region,
    dsu.sub_region,
    dsu.territory,
    dsu.segment,
    dsu.sales_leader,
    dsu.quota_cntry_l_1,
    dsu.quota_cntry_l_2,
    dsu.quota_mgr_l_1,
    dsu.quota_mgr_l_2,
    dsu.quota_mgr_l_3,
    dsu.manager,
    dsu.role,

    fr.revenue_date,
    fr.sales_revenue_date,
    iff(fc.contract_type ilike '%eor%' and (fr.revenue_stream_id != 10 or fr.revenue_stream_id is null), coalesce(fec.first_deposit_paid_at, fr.sales_revenue_date), fr.sales_revenue_date) as crediting_date,
    fr.invoice_id,
    fr.profile_id,
    coalesce(fr.organization_id,fc.organization_id) as organization_id,
    fr.is_new_company,
    fr.is_new_company_1mth,
    fr.is_new_contract,
    fr.is_org_active_in_revenue_month,
    fr.revenue_activity_type,
    fr.company_description,
    fr.revenue_in_usd,
    dcpm.multiplier,
    dense_rank() over (partition by fc.contract_id, rs.revenue_stream order by crediting_date, fr.invoice_id) as payment_rank,
    case
        when fc.contract_type = 'eor'
            and fec.exclusivity_end is not null
            and (fr.revenue_stream_id != 10 or fr.revenue_stream_id is null)
                then fec.management_fee_usd * 0.5
        when fc.contract_type = 'eor'
            and fec.exclusivity_end is null
            and (fr.revenue_stream_id != 10 or fr.revenue_stream_id is null)
                then fec.management_fee_usd
        when (fc.contract_type != 'eor' or fr.revenue_stream_id = 10)
            then fr.revenue_in_usd
    end as rev_eor_adjusted,
    round(case
        when fc.contract_type = 'eor'
            and fec.exclusivity_end is not null
            and (fr.revenue_stream_id != 10 or fr.revenue_stream_id is null)
            and dense_rank() over (partition by fc.contract_id, rs.revenue_stream order by crediting_date, fr.invoice_id) = 1
                then fec.management_fee_usd * 0.5
        when fc.contract_type = 'eor'
            and fec.exclusivity_end is null
            and (fr.revenue_stream_id != 10 or fr.revenue_stream_id is null)
            and dense_rank() over (partition by fc.contract_id, rs.revenue_stream order by crediting_date, fr.invoice_id) = 1
                then fec.management_fee_usd
        when (fc.contract_type != 'eor' or fr.revenue_stream_id = 10)
            and dense_rank() over (partition by fc.contract_id, rs.revenue_stream order by crediting_date, fr.invoice_id) = 1
            then fr.revenue_in_usd
    end,2) * dcpm.multiplier as crediting_revenue_in_usd,
    fr.revenue_key,

    iff(rs.revenue_stream is null and crediting_revenue_in_usd is not null, 'eorRevenues', rs.revenue_stream) as revenue_stream,
    iff(rs.revenue_category is null and crediting_revenue_in_usd is not null, 'EOR', rs.revenue_category) as revenue_category
    from {{ ref('fact_contracts') }} as fc
    left join {{ ref('dim_team') }} as dt
        on fc.team_id = dt.team_id
    left join {{ ref('fact_eor_contracts') }} as fec
        on fc.contract_id = fec.contract_id
    left join {{ ref('dim_eors') }} eor
        on fec.eor_id = eor.eor_id
    left join {{ ref('dim_organization') }} as dor
        on fc.organization_id = dor.organization_id
    left join crediting_window_start cws
        on fc.organization_id = cws.organization_id
    left join {{ ref('fact_revenues') }} as fr
            on fc.contract_id = fr.contract_id
            and fr.contract_id is not null
            and fr.organization_id is not null
            and not (fr.revenue_stream_id = 10 and fr.revenue_in_usd = 0)
    left join {{ ref('fact_invoices') }} as fi
            on fr.invoice_id = fi.invoice_id
    left join {{ ref('dim_revenue_stream') }} as rs
        on fr.revenue_stream_id = rs.revenue_stream_id
    left join quotas_table as dsu
        on fc.owner_id = dsu.user_id
        and (crediting_date >= dsu.valid_from and crediting_date < dsu.valid_to)
    left join {{ source('google_sheets', 'credit_period_multipliers') }} as dcpm
        on dsu.region = dcpm.region
        and dsu.segment = dcpm.segment
        and crediting_date::date - cws.crediting_window_start_at::date between dcpm.window_days_from and dcpm.window_days_to
        and (crediting_date >= dcpm.valid_from and crediting_date < dcpm.valid_to)
    left join mrr
        on fc.contract_id = mrr.contract_id
where fc.contract_type not in ('commission', 'employee', 'shield_msa', 'unknown', 'global_payroll')