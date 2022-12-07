{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revops',
    tags = ['do_not_run'],
    enabled = false
) }}

/* --------------------------------------------------------------------- */
/*  Query to get all contracts; join with eor table for eor data.        */
/*                                                                       */
/*                                                                       */
/* --------------------------------------------------------------------- */

/*
Revops not using them for now
https://letsdeel.slack.com/archives/C026MJ7EKM4/p1670423698686359?thread_ts=1670412214.608909&cid=C026MJ7EKM4
 */

with mrr as (
    select
        contract_id,
        sum(mrr_in_usd) as mrr
    from {{ ref('fact_revenues') }}
    where to_char(revenue_date, 'YYYY-MM') = to_char(current_date() - interval '1 month', 'YYYY-MM')
    group by 1
),

contracts as (
    select
        fc.contract_id,
        fc.team_id,
        fc.eor_team_id,
        fc.organization_id,
        fc.contract_oid,
        dor.account_name,
        dor.name as company_name,
        dor.legal_company_name_clean,
        fc.admin_dash_link,
        case
            when fc.contract_type = 'eor'
                then 'eor'
            when dt.name like '%Deel Shield%'
                or dt.is_deel_shield = true
                then 'shield'
            when fc.contract_type in
                 ('payg_milestones', 'milestones', 'ongoing_time_based', 'time_based', 'pay_as_you_go_time_based', 'payg_tasks')
                then 'contractor'
            when fc.contract_type = 'other'
                then 'other'
            else 'other'
        end as contract_category,
        case
            when fc.contract_type = 'eor'
                and eor.eor_type = 'deel'
                and fec.exclusivity_end is null
                then 'deel_eor'
            when fc.contract_type = 'eor'
                and eor.eor_type = 'partner'
                then 'partner_eor'
            when fc.contract_type = 'eor'
                and eor.eor_type = 'affiliate'
                then 'affiliate_eor'
            when fc.contract_type = 'eor'
                and fec.exclusivity_end is not null
                then 'free_eor'
            else fc.contract_type
        end as contract_type,
        fc.is_shielded,
        iff(contract_category = 'eor', fec.management_fee_usd, mrr.mrr) as total_price_per_month,     --FOR IC (PRICING_AMOUNT_USD) CAN INCLUDE MORE THAN JUST MGMT FEES, I.E. EQUIPMENT FEE
        dt.amount_flat,
        dt.amount_free,
        dt.amount_per_contract,
        dt.amount_per_equipment,
        fc.first_payment_at,
        fc.effective_date,
        fec.exclusivity_end,
        fec.first_deposit_paid_at,
        fec.actual_start_date,
        iff(fc.client_signed_at is not null and fc.contractor_signed_at is not null, iff(fc.client_signed_at > fc.contractor_signed_at,fc.client_signed_at,fc.contractor_signed_at),null) as max_date_signing,
        iff(fec.exclusivity_end is not null, 'discount/fee', 'standard') as contract_disp,                        --used to identify contracts with discounts
        fc.status,
        dor.owner_id as current_org_owner_id,
        dor.account_owner as current_org_owner_name,
        fc.owner_id as contract_owner_id
    from
       {{ ref('fact_contracts') }} as fc
        left join {{ ref('fact_eor_contracts') }} as fec
            on fc.contract_id = fec.contract_id
        left join {{ ref('dim_eors') }} eor
            on fec.eor_id = eor.eor_id
        left join {{ ref('dim_team') }} as dt
            on fc.team_id = dt.team_id
        left join {{ ref('dim_organization') }} as dor
            on fc.organization_id = dor.organization_id
        left join mrr
            on fc.contract_id = mrr.contract_id
    where
        fc.contract_type not in ('commission', 'employee', 'unknown', 'global_payroll') --contracts that will not be added into overall count

),

/* --------------------------------------------------------------------- */
/*  Query to min date of each organization to get the starting point     */
/*  for the crediting window.                                            */
/*                                                                       */
/* --------------------------------------------------------------------- */

min_org_dt as (
    select
        fc.organization_id,
        to_date(min(
        case when fc.contract_type = 'eor' and fec.first_deposit_paid_at is not null and fc.first_payment_at is not null then
                (case
                    when fec.first_deposit_paid_at <= fc.first_payment_at then fec.first_deposit_paid_at
                    else fc.first_payment_at
                end)
            when fc.contract_type = 'eor' and (fec.first_deposit_paid_at is not null or fc.first_payment_at is not null) then coalesce(fec.first_deposit_paid_at, fec.sow_effective_date)
            when fc.contract_type = 'eor' and fec.first_deposit_paid_at is null and fc.first_payment_at is null and fc.contractor_signed_at is not null and fc.client_signed_at is not null then fec.sow_effective_date
            when fc.contract_type != 'eor' then fc.first_payment_at
          end )) as crediting_window_start_dt
    from
         {{ ref('fact_contracts') }} as fc
            left join {{ ref('fact_eor_contracts') }} as fec
            on fc.contract_id = fec.contract_id
    where
        fc.organization_id is not null
        and fc.contract_type not in ('commission', 'employee', 'unknown', 'global_payroll')
    group by 1
),


/* --------------------------------------------------------------------- */
/*  Query to get revenues for contracts and break out eorgrid revenue   */
/*  into a health_fee and pension_fee                                    */
/*                                                                       */
/* --------------------------------------------------------------------- */

revenue as (
    select
        fr.revenue_date,
        fr.sales_revenue_date,
        fr.contract_id,
        fr.organization_id,
        fr.invoice_id,
        fi.issued_at as invoice_date,
        fr.revenue_stream_id,
        rs.revenue_category,
        rs.revenue_stream,
        fr.revenue_in_usd,
        fr.is_new_company,
        fr.is_new_contract,
        case
            when fr.revenue_stream_id = 10 and fr.revenue_in_usd = round(erg.health_fee_usd, 2) then 'health_fee'
            when fr.revenue_stream_id = 10 and fr.revenue_in_usd = round(erg.pension_fee_usd, 2) then 'pension_fee'
            else 'na'
        end as grid_breakdown,                                                                                                           --Break out grid revenue as health_fee is only one being credited
        dense_rank() over (partition by fr.contract_id, rs.revenue_stream_id order by fr.revenue_date, fr.invoice_id) as payment_rank --rank payments to get the first payment for crediting purposes; changed sales_revenue_date to revenue_date
    from
        {{ ref('fact_revenues') }} as fr
            left outer join {{ ref('dim_revenue_stream') }} as rs
            on fr.revenue_stream_id = rs.revenue_stream_id
            left outer join {{ ref('fact_eor_revenue_grid') }} as erg
            on fr.invoice_id = erg.invoice_id
            left outer join {{ ref('fact_invoices') }} as fi
            on fr.invoice_id = fi.invoice_id
    where
        fr.revenue_stream_id in (5, 9, 10, 28, 29, 34) --shield, eorRevenue, eorGrid,saasRevenues,ServiceFee premium
        and grid_breakdown != 'pension_fee' --remove pension fee as not included in crediting
),

/* --------------------------------------------------------------------- */
/*  Query to get all AE's and their region/segment pairs.                */
/*  This will determine the length of the crediting window.              */
/*                                                                       */
/* --------------------------------------------------------------------- */

quota as (
    select distinct
        user_id,
        region,
        sub_region,
        territory,
        segment,
        sales_leader,
        quota_cntry_l_1 as quota_cntry_l1,
        quota_cntry_l_2 as quota_cntry_l2,
        quota_mgr_l_1 as quota_mgr_l1,
        quota_mgr_l_2 as quota_mgr_l2,
        quota_mgr_l_3 as quota_mgr_l3,
        manager,
        role,
        name,
        valid_from,
        valid_to
    from
         {{ ref('dim_sales_quotas') }}
    where
        user_id is not null
        and user_id != 'Not Found'
      --  and current_timestamp between valid_from and valid_to
),

/* --------------------------------------------------------------------- */
/*  Create table to help identify max duration for each segment region   */
/*  pair.                                                                */
/*                                                                       */
/* --------------------------------------------------------------------- */

cdt_win_end as (
    select
        segment,
        region,
        valid_from,
        valid_to,
        max(window_days_to) as window_dur
    from
       {{ ref('dim_crediting_multipliers') }}
    where
        multiplier > 0
    group by
        1,2,3,4
),

/* --------------------------------------------------------------------- */
/*  Create base table with revenue information and crediting window.     */
/*  Calculate the credited revenue amount.                                */
/*                                                                       */
/* --------------------------------------------------------------------- */
base_table_1 as (
    select
        tc.contract_id,
        tc.team_id,
        tc.eor_team_id,
        tc.organization_id,
        tc.contract_oid,
        ro.can_skip_deposit,
        tc.account_name,
        tc.company_name,
        tc.legal_company_name_clean,
        tc.admin_dash_link,
        tc.contract_category,
        tc.contract_type,
        tc.is_shielded,
        tc.total_price_per_month,
        tc.amount_flat,
        tc.amount_free,
        tc.amount_per_contract,
        tc.amount_per_equipment,
        tc.first_payment_at, --paid_at
        tc.effective_date,
        tc.exclusivity_end,
        tc.first_deposit_paid_at,
        tc.actual_start_date,
        tc.max_date_signing,
        tc.contract_disp,
        tc.status,
        tc.current_org_owner_id,
        tc.current_org_owner_name,
        tc.contract_owner_id,
        tq.name as contract_owner_name,
        tq.region,
        tq.sub_region,
        tq.territory,
        tq.segment,
        tr.revenue_date,
        tr.sales_revenue_date,
        tr.invoice_date,
        tr.invoice_id,
        tr.revenue_stream_id,
        tr.revenue_category,
        tr.revenue_stream,
        tr.revenue_in_usd,
        tr.revenue_in_usd as adjusted_rv_for_counts,
        tr.grid_breakdown,
        tr.payment_rank,
        tr.is_new_company,
        tr.is_new_contract,
        tmod.crediting_window_start_dt,
        dateadd(days,tcwe.window_dur,tmod.crediting_window_start_dt) as crediting_window_end_dt,
        tr.revenue_date as crediting_date,
        to_date(date_trunc(month, tr.revenue_date)) as credit_report_date, --changed from sales_revenue_date to revenue_date
        cmp.multiplier,
        iff(tr.revenue_stream_id = 9, 0, iff(tr.payment_rank = 1, iff(tr.revenue_stream_id = '34', 50 * coalesce(cmp.multiplier, 0),coalesce(tr.revenue_in_usd, 0) * coalesce(cmp.multiplier, 0)), 0)) as credited_revenue
    from
        contracts as tc
            left outer join {{ active_snapshot('organizations_snapshot') }} as ro
            on tc.organization_id = ro.organization_id
            left join min_org_dt as tmod
            on tc.organization_id = tmod.organization_id
            left join revenue as tr
            on tc.contract_id = tr.contract_id
            left join quota as tq
            on tc.current_org_owner_id = tq.user_id
                and (iff(tc.contract_category ilike '%eor%' and (tr.revenue_stream_id != 10 or tr.revenue_stream_id is null),coalesce(coalesce(tc.first_deposit_paid_at,tr.revenue_date),tc.actual_start_date), tr.revenue_date) >= tq.valid_from and iff(tc.contract_category ilike '%eor%' and (tr.revenue_stream_id != 10 or tr.revenue_stream_id is null),coalesce(coalesce(tc.first_deposit_paid_at,tr.revenue_date),tc.actual_start_date), tr.revenue_date) < tq.valid_to) --changed from sales_revenue_date to revenue_date
            left join {{ ref('dim_crediting_multipliers') }} as cmp
            on tq.region = cmp.region
                and tq.segment = cmp.segment
                and tr.revenue_date::date - tmod.crediting_window_start_dt::date between cmp.window_days_from and cmp.window_days_to --identify which multiplier to use based on days between credit start and revenue date; changed from sales_revenue_date to revenue_date
                and (tr.revenue_date >= cmp.valid_from and tr.revenue_date < cmp.valid_to) --identify which multiplier ranges are valid for the timeframe of when revenue is recognized ; changed from sales_revenue_date to revenue_date
             left join cdt_win_end as tcwe
            on tq.region = tcwe.region
                and tq.segment = tcwe.segment
                and (iff(tc.contract_category ilike '%eor%' and (tr.revenue_stream_id != 10 or tr.revenue_stream_id is null),coalesce(coalesce(tc.first_deposit_paid_at,tr.revenue_date),tc.actual_start_date), tr.revenue_date) >= tcwe.valid_from and iff(tc.contract_category ilike '%eor%' and (tr.revenue_stream_id != 10 or tr.revenue_stream_id is null),coalesce(coalesce(tc.first_deposit_paid_at,tr.revenue_date),tc.actual_start_date), tr.revenue_date) < tcwe.valid_to)

),

/* --------------------------------------------------------------------- */
/*  Create table to identify if an EOR has any revneue.                  */
/*                                                                       */
/*                                                                       */
/* --------------------------------------------------------------------- */
contract_rev as (
    select
        contract_id,
        sum(iff(revenue_stream_id = 9,revenue_in_usd, 0)) as eor_rev
    from
        base_table_1
    group by 1
),

/* --------------------------------------------------------------------- */
/*  Create table with only management fees for EORs.                     */
/*  was created due to free eors and eors that start later than first    */
/*  deposit paid at                                                      */
/* --------------------------------------------------------------------- */

base_table_2 as (
    select distinct
        tbt.contract_id,
        tbt.team_id,
        tbt.eor_team_id,
        tbt.organization_id,
        tbt.contract_oid,
        tbt.can_skip_deposit,
        tbt.account_name,
        tbt.company_name,
        tbt.legal_company_name_clean,
        tbt.admin_dash_link,
        tbt.contract_category,
        tbt.contract_type,
        tbt.is_shielded,
        tbt.total_price_per_month,
        tbt.amount_flat,
        tbt.amount_free,
        tbt.amount_per_contract,
        tbt.amount_per_equipment,
        tbt.first_payment_at,
        tbt.effective_date,
        tbt.exclusivity_end,
        tbt.first_deposit_paid_at,
        tbt.actual_start_date,
        tbt.max_date_signing,
        tbt.contract_disp,
        tbt.status,
        tbt.current_org_owner_id,
        tbt.current_org_owner_name,
        tbt.contract_owner_id,
        tbt.contract_owner_name,
        tbt.region,
        tbt.sub_region,
        tbt.territory,
        tbt.segment,
        null as revenue_date,
        null as sales_revenue_date,
        null as invoice_date,
        null as invoice_id,
        '9' as revenue_stream_id,
        'EOR' as revenue_category,
        'eorRevenues' as revenue_stream,
        null as revenue_in_usd,
        tbt.total_price_per_month as adjusted_rv_for_counts,
        'na' as grid_breakdown,
        '1' as payment_rank,
        null as is_new_company,
        null as is_new_contract,
        tbt.crediting_window_start_dt,
        tbt.crediting_window_end_dt,
        coalesce(tbt.first_deposit_paid_at, tbt.actual_start_date) as crediting_date,
        to_date(date_trunc(month, coalesce(tbt.first_deposit_paid_at, tbt.actual_start_date))) as credit_report_date,
        cmp.multiplier,
        case
            when tbt.contract_type = 'free_eor' then coalesce(tbt.total_price_per_month, 0) * coalesce(cmp.multiplier, 0) * .5
            when tbt.first_deposit_paid_at is not null and tbt.contract_type in ('partner_eor', 'affiliate_eor') then 250 * coalesce(cmp.multiplier, 0)
            when tbt.first_deposit_paid_at is not null and tbt.contract_type != 'free_eor' then coalesce(tbt.total_price_per_month, 0) * coalesce(cmp.multiplier, 0)
            when tbt.first_deposit_paid_at is null and tbt.can_skip_deposit = true then coalesce(tbt.total_price_per_month, 0) * coalesce(cmp.multiplier, 0)
            when tbt.first_deposit_paid_at is null and tbt.can_skip_deposit = false and cr.eor_rev > 0 then coalesce(tbt.total_price_per_month, 0) * coalesce(cmp.multiplier, 0)
            else 0
        end as credited_revenue
    from
        base_table_1 as tbt
            left outer join contract_rev as cr
            on tbt.contract_id = cr.contract_id
            left outer join {{ ref('dim_crediting_multipliers') }} as cmp
            on tbt.region = cmp.region
                and tbt.segment = cmp.segment
                and coalesce(tbt.first_deposit_paid_at,tbt.actual_start_date)::date - tbt.crediting_window_start_dt::date between cmp.window_days_from and cmp.window_days_to
                and (coalesce(tbt.first_deposit_paid_at,tbt.actual_start_date) >= cmp.valid_from and coalesce(tbt.first_deposit_paid_at,tbt.actual_start_date) < cmp.valid_to)
    where
        tbt.contract_category = 'eor'
        and (tbt.revenue_stream_id is null or tbt.revenue_stream_id = 9) -- fix for double entries for mid year promotions?
)

/* --------------------------------------------------------------------- */
/*  Union both tables together to create Final Base Table with all       */
/*  revenue, contract, and AE info                                       */
/*  --should create this as a standalone table                           */
/* --------------------------------------------------------------------- */

select
    bt1.contract_id,
    bt1.team_id,
    bt1.eor_team_id,
    bt1.organization_id,
    bt1.contract_oid,
    bt1.can_skip_deposit,
    bt1.account_name,
    bt1.company_name,
    bt1.legal_company_name_clean,
    bt1.admin_dash_link,
    bt1.contract_category,
    bt1.contract_type,
    bt1.is_shielded,
    bt1.total_price_per_month,
    bt1.amount_flat,
    bt1.amount_free,
    bt1.amount_per_contract,
    bt1.amount_per_equipment,
    bt1.first_payment_at,
    bt1.effective_date,
    bt1.exclusivity_end,
    bt1.first_deposit_paid_at,
    bt1.actual_start_date,
    bt1.max_date_signing,
    bt1.contract_disp,
    bt1.status,
    bt1.current_org_owner_id,
    bt1.current_org_owner_name,
    bt1.contract_owner_id,
    bt1.contract_owner_name,
    bt1.region,
    bt1.sub_region,
    bt1.territory,
    bt1.segment,
    bt1.revenue_date,
    bt1.sales_revenue_date,
    bt1.invoice_date,
    bt1.invoice_id,
    bt1.revenue_stream_id,
    bt1.revenue_category,
    bt1.revenue_stream,
    bt1.revenue_in_usd,
    bt1.adjusted_rv_for_counts,
    bt1.grid_breakdown,
    bt1.payment_rank,
    bt1.is_new_company,
    bt1.is_new_contract,
    bt1.crediting_window_start_dt,
    bt1.crediting_window_end_dt,
    bt1.crediting_date,
    bt1.credit_report_date,
    bt1.multiplier,
    bt1.credited_revenue
from base_table_1 as bt1
union all
select
    bt2.contract_id,
    bt2.team_id,
    bt2.eor_team_id,
    bt2.organization_id,
    bt2.contract_oid,
    bt2.can_skip_deposit,
    bt2.account_name,
    bt2.company_name,
    bt2.legal_company_name_clean,
    bt2.admin_dash_link,
    bt2.contract_category,
    bt2.contract_type,
    bt2.is_shielded,
    bt2.total_price_per_month,
    bt2.amount_flat,
    bt2.amount_free,
    bt2.amount_per_contract,
    bt2.amount_per_equipment,
    bt2.first_payment_at,
    bt2.effective_date,
    bt2.exclusivity_end,
    bt2.first_deposit_paid_at,
    bt2.actual_start_date,
    bt2.max_date_signing,
    bt2.contract_disp,
    bt2.status,
    bt2.current_org_owner_id,
    bt2.current_org_owner_name,
    bt2.contract_owner_id,
    bt2.contract_owner_name,
    bt2.region,
    bt2.sub_region,
    bt2.territory,
    bt2.segment,
    bt2.revenue_date,
    bt2.sales_revenue_date,
    bt2.invoice_date,
    bt2.invoice_id,
    bt2.revenue_stream_id,
    bt2.revenue_category,
    bt2.revenue_stream,
    bt2.revenue_in_usd,
    bt2.adjusted_rv_for_counts,
    bt2.grid_breakdown,
    bt2.payment_rank,
    bt2.is_new_company,
    bt2.is_new_contract,
    bt2.crediting_window_start_dt,
    bt2.crediting_window_end_dt,
    bt2.crediting_date,
    bt2.credit_report_date,
    bt2.multiplier,
    bt2.credited_revenue
from base_table_2 as bt2