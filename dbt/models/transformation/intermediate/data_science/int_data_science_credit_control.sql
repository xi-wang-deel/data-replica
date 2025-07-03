-- int_data_science_credit_control

{{ config(
    materialized = 'table',
    schema = 'data_science',
    tags = ['ds_monthly']
) }}

with ever_had_eor_contract as (
    select
        client_legal_entity_id,
        count(distinct contract_id) as count_eor_contracts_ever,
        count(distinct iff(is_active_now, contract_id, null)) as count_eor_contracts_active
    from {{ ref('int_contracts') }}
    where contract_type = 'eor'
    group by all
),

entity_monthly_analysis as (
    select distinct
        icr.analysed_month,
        c.client_legal_entity_id as legal_entity_id,
        eec.count_eor_contracts_ever
    from {{ ref('int_churn_and_retention') }} as icr
        left join {{ ref('int_contracts') }} as c
            on icr.contract_id = c.contract_id
        inner join ever_had_eor_contract as eec
            on c.client_legal_entity_id = eec.client_legal_entity_id
),

---------------------------------------------
-------------------Features------------------
---------------------------------------------
-- DONE Country of entity
entity_details as (
    select
        legal_entity_id,
        organization_id,
        country_code,
        sic_number,
        legal_entity_name
    from {{ ref('int_legal_entity') }}
),

-- DONE Is Enterprise level client/ has whitelist tag
-- DONE Tenure as a client in months
org_details as (
    select
        organization_id,
        credit_control_tags_list,
        company_segment
    from {{ ref('base_organization') }}
),

-- DONE Number of active contracts 
contract_details as (
    select
        aca.client_legal_entity_id,
        date_trunc(month, aca.date) as reporting_month,
        count(distinct aca.contract_id) as count_total_contracts_active,
        count(distinct iff(aca.contract_type_main = 'eor', aca.contract_oid, null)) as count_eor_contracts_active,
        count(
            distinct iff(aca.contract_type_main = 'ic' and aca.is_shielded = true, aca.contract_oid, null)
        ) as count_cor_contracts_active,
        count(distinct iff(aca.contract_type_group = 'gp', aca.contract_oid, null)) as count_gp_contracts_active,
        count(distinct iff(aca.contract_type_group = 'peo', aca.contract_oid, null)) as count_peo_contracts_active
    from
        {{ ref('int_contract_activity_daily') }} as aca
        inner join {{ ref('int_contracts') }} as fc
            on aca.contract_oid = fc.contract_oid
        left join {{ ref('int_eor_contracts') }} as fec
            on fc.contract_id = fec.contract_id
        left join {{ ref('int_hris_profiles') }} as hp
            on fc.hris_profile_id = hp.hris_profile_id
    where
        aca.is_month_last_day_or_now = 1
        and aca.is_active_on_date = true
    group by all
),


-- DONE % currently overdue invoices out of total invoices
-- DONE % ever overdue invoices out of total invoices
-- DONE % invoices paid late in last 6 months
-- DONE Avg days to pay (target for netx if consistently late)
-- Monthly payout in USD
-- Monthly burn
-- Volume paid

eor_invoices_details as (
    select
        date_trunc(month, issued_at)::date as issued_month,
        recipient_legal_entity_id,
        count(distinct iff(status = 'paid', invoice_id, null)) as count_paid_eor_invoices,
        count(distinct iff(due_date < coalesce(
            case
                when payment_method_type = 'pull' and status = 'paid' then paid_at
                when payment_method_type = 'push' and status = 'paid' then money_received_at
            end, current_date
        ), invoice_id, null)) as count_overdue_eor_invoices,
        avg(datediff(day, issued_at, case
            when payment_method_type = 'pull' and status = 'paid' then paid_at
            when payment_method_type = 'push' and status = 'paid' then money_received_at
        end)) as avg_days_to_pay,
        sum(amount_usd) as total_issued_eor_usd,
        sum(iff(status = 'paid', amount_usd, 0)) as total_paid_eor_usd,
        sum(iff(due_date < coalesce(
            case
                when payment_method_type = 'pull' and status = 'paid' then paid_at
                when payment_method_type = 'push' and status = 'paid' then money_received_at
            end, current_date
        ), amount_usd, 0)) as total_overdue_eor_usd
    from {{ ref('int_child_invoices') }}
    where
        status in ('paid', 'pending', 'processing') -- taking only issued invoices
        and (contract_type in ('eor_management_fee', 'eor_one_off_management_fee', 'eor') or type = 'EOR_DEPOSIT') -- EOR invoices only
    group by all
),

-- Days since last payment
-- Deposits held / avg monthly EOR burn (are we covered)
deposit_details as (
    select
        legal_entity_id,
        date_trunc(month, transacted_date) as transacted_month,
        sum(invoice_amount_usd_todays_fx_rate) as sum_invoice_amount_usd_todays_fx_rate
    from {{ ref('int_deposit_liabilities') }}
    where type = 'eor'
    group by all
),

-- Count terminations last 30 days/total active contracts
terminations_details as (
    select
        date_trunc(month, ct.termination_created_at)::date as termination_created_month,
        c.client_legal_entity_id,
        count(distinct ct.contract_id) as count_contracts_w_terminations
    from {{ ref('int_contract_terminations') }} as ct
        inner join {{ ref('int_contracts') }} as c
            on ct.contract_id = c.contract_id
    group by all
),

-- -- Days since last org admin login date
client_login_details as (
    select
        op.organization_id,
        max(p.last_login)::date as last_login_date
    from {{ ref('int_organization_profiles') }} as op
        left join {{ ref('int_profile') }} as p
            on op.profile_id = p.profile_id
    where op.role = 'ORGANIZATION_ADMIN'
    group by all
),

-- DONE Has insurance boolean
-- DONE Insurance value held
current_exchange_rate as (
    select
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
    where
        from_currency = 'USD' /* Currently, all rates are in USD. This condition is included in case it changes in the future */
        and date_trunc(day, conversion_date) = current_date()
),

creditsafe_details as (
    select
        cs.legal_entity_id,
        cs.credit_score,
        iff(
            try_to_number(left(cs.credit_score, 1)) >= 0,
            case
                when left(cs.credit_score, 1) = 0 then 'E'
                when left(cs.credit_score, 1) <= 29 then 'D'
                when left(cs.credit_score, 1) <= 50 then 'C'
                when left(cs.credit_score, 1) <= 70 then 'B'
                when left(cs.credit_score, 1) <= 100 then 'A'
            end, upper(left(cs.credit_score, 1)
            )
        ) as credit_score_cleaned,
        cs.credit_limit_currency,
        cs.credit_limit as credit_limit_lc,
        cs.credit_limit / fx.fx_rate as credit_limit_usd,
        cs.insurance_buyer_id is not null as has_insurance,
        cs.insurance_amount as insurance_amount_lc
    from {{ ref('stg_deel_credit_control__entity_credit_profiles') }} as cs
        left join current_exchange_rate as fx
            on
                iff((cs.credit_limit >= 0 or cs.insurance_amount >= 0) and cs.credit_limit_currency is null, 'USD', cs.credit_limit_currency)
                = fx.to_currency
),

bad_credit_control_tags as (
    select
        organization_id,
        min(created_at)::date as first_bad_tag_created_date
    from {{ ref('int_credit_control_tags') }}
    where tag_key in ('BANKRUPT', 'IN_DEBT_COLLECTION', 'ON_PAYMENT_PLAN', 'TERMINATION_IN_PROGRESS', 'PAYMENTS_LITIGATION', 'UNCOLLECTIBLE')
    group by all
),

orgs_wo_tags_fallback_w_overdue_more_than_60_days as (
    select
        ci.recipient_legal_entity_id,
        min(ci.due_date::date + 60) as due_date_plus_60_days
    from {{ ref('int_cached_overdue_invoices') }} as oi
        left join {{ ref('int_child_invoices') }} as ci
            on oi.invoice_id = ci.invoice_id
    where
        oi.product_category = 'EOR'
        and (ci.is_written_off = false or ci.is_written_off is null)
        and oi.status in ('paid', 'pending', 'processing')
        and oi.days_overdue > 60
    group by all
),

eor_debt_details as (
    select
        ci.recipient_legal_entity_id,
        date_trunc(month, oi.reporting_date) as reporting_month,
        sum(oi.amount_usd) as sum_eom_eor_debt_usd,
        max(oi.days_overdue) > 90 as has_more_than_90_days_overdue_eor_invoices,
        max(oi.days_overdue) > 60 as has_more_than_60_days_overdue_eor_invoices,
        max(oi.days_overdue) > 30 as has_more_than_30_days_overdue_eor_invoices,
        max(oi.days_overdue) > 15 as has_more_than_15_days_overdue_eor_invoices
    from {{ ref('int_cached_overdue_invoices') }} as oi
        left join {{ ref('int_child_invoices') }} as ci
            on oi.invoice_id = ci.invoice_id
    where
        oi.product_category = 'EOR'
        and (ci.is_written_off = false or ci.is_written_off is null)
        and oi.status in ('paid', 'pending', 'processing')
        and (
            oi.reporting_date = last_day(oi.reporting_date, month) and date_trunc(month, oi.reporting_date) != date_trunc(month, current_date())
            or oi.reporting_date = current_date()
        )
    group by all
),

eor_debt_details_fallback as (
    select
        ci.recipient_legal_entity_id,
        date_trunc(month, oi.date) as reporting_month,
        sum(oi.amount_usd) as sum_eom_eor_debt_usd,
        max(oi.overdue_days_cnt) > 90 as has_more_than_90_days_overdue_eor_invoices,
        max(oi.overdue_days_cnt) > 60 as has_more_than_60_days_overdue_eor_invoices,
        max(oi.overdue_days_cnt) > 30 as has_more_than_30_days_overdue_eor_invoices,
        max(oi.overdue_days_cnt) > 15 as has_more_than_15_days_overdue_eor_invoices
    from {{ ref('int_credit_control') }} as oi
        left join {{ ref('int_child_invoices') }} as ci
            on oi.invoice_id = ci.invoice_id
    where
        oi.product_category = 'EOR'
        and (ci.is_written_off = false or ci.is_written_off is null)
        and ci.status in ('paid', 'pending', 'processing')
        and (oi.date = last_day(oi.date, month) and date_trunc(month, oi.date) != date_trunc(month, current_date()) or oi.date = current_date())
    group by all
),

payments_details as (
    select
        organization_id,
        min(case
            when payment_method_type = 'pull' and status = 'paid' then paid_at
            when payment_method_type = 'push' and status = 'paid' then money_received_at
        end)::date as first_payment_date,
        max(case
            when payment_method_type = 'pull' and status = 'paid' then paid_at
            when payment_method_type = 'push' and status = 'paid' then money_received_at
        end)::date as last_payment_date
    from {{ ref('int_payment_statements') }}
    where status = 'paid'
    group by all
),

country_risk_mapping as (
    select distinct
        iso_country_code as country_code,
        risk_value
    from {{ ref('aml_country_risk') }}
),

high_risk_industries as (
    select distinct ris.sic_code::varchar as sic_code
    from {{ ref('aml_industry_risk') }} as ris
),

---------------------------------------------
--------------------Joins--------------------
---------------------------------------------

joins as (
    select
    -- Entity spine
        {{ dbt_utils.generate_surrogate_key(['s.analysed_month', 's.legal_entity_id']) }} as unique_key,
        s.analysed_month,
        s.legal_entity_id,

        -- Enitity details
        s.count_eor_contracts_ever,

        -- Org details
        od.company_segment,

        -- Contract details 
        cd.count_total_contracts_active,
        cd.count_eor_contracts_active,
        cd.count_cor_contracts_active,
        cd.count_gp_contracts_active,
        cd.count_peo_contracts_active,

        -- EOR invoices details
        eid.avg_days_to_pay,
        eid.count_paid_eor_invoices,
        eid.count_overdue_eor_invoices,
        eid.total_issued_eor_usd,
        eid.total_overdue_eor_usd,
        div0(eid.total_overdue_eor_usd, eid.total_issued_eor_usd) as pct_overdue_usd,
        div0(
            sum(max(eid.total_overdue_eor_usd))
                over (partition by s.legal_entity_id order by s.analysed_month asc rows between 5 preceding and current row),
            sum(max(eid.total_issued_eor_usd))
                over (partition by s.legal_entity_id order by s.analysed_month asc rows between 5 preceding and current row)
        ) as pct_l6m_overdue_usd,


        -- Creditsafe details
        csd.credit_score_cleaned,
        csd.credit_limit_usd,
        coalesce(csd.has_insurance, false) as has_insurance,

        -- Other features
        crm.risk_value as country_risk_value,
        hri.sic_code is not null as is_high_risk_industry,

        -- Deposit details
        sum(dd.sum_invoice_amount_usd_todays_fx_rate) as sum_deposit_amount_usd,
        avg(max(eid.total_issued_eor_usd))
            over (partition by s.legal_entity_id order by s.analysed_month asc rows between 5 preceding and current row)
            as avg_l6m_monthly_burn_usd,

        -- Bad tags
        bcct.first_bad_tag_created_date,
        bcct.organization_id is not null or fb.recipient_legal_entity_id is not null as is_bad_debt_60d,

        -- EOR debt details
        edd.sum_eom_eor_debt_usd as eor_debt,
        coalesce(
            edd.sum_eom_eor_debt_usd,
            sum(max(eid.total_issued_eor_usd - eid.total_paid_eor_usd)) over (partition by s.legal_entity_id order by s.analysed_month asc)
        ) as sum_eom_eor_debt_usd, -- debt approximation including before October 2024
        coalesce(edd.has_more_than_90_days_overdue_eor_invoices, eddf.has_more_than_90_days_overdue_eor_invoices, false)
            as c_has_more_than_90_days_overdue_eor_invoices,
        coalesce(edd.has_more_than_60_days_overdue_eor_invoices, eddf.has_more_than_60_days_overdue_eor_invoices, false)
            as c_has_more_than_60_days_overdue_eor_invoices,
        coalesce(edd.has_more_than_30_days_overdue_eor_invoices, eddf.has_more_than_30_days_overdue_eor_invoices, false)
            as c_has_more_than_30_days_overdue_eor_invoices,
        coalesce(edd.has_more_than_15_days_overdue_eor_invoices, eddf.has_more_than_15_days_overdue_eor_invoices, false)
            as c_has_more_than_15_days_overdue_eor_invoices,

        -- Payment details
        pd.last_payment_date,
        datediff(month, pd.first_payment_date, s.analysed_month) as tenure_months,

        -- Terminations details
        coalesce(td.count_contracts_w_terminations, 0) as count_contracts_w_terminations,

        -- Client details

        -- Custom entity debt status
        date_trunc(month, min(fb.due_date_plus_60_days)) as min_overdue_due_date_plus_60_days,
        coalesce(
            min(min(iff(c_has_more_than_60_days_overdue_eor_invoices, s.analysed_month, null))) over (partition by s.legal_entity_id),
            max(max(s.analysed_month)) over (partition by s.legal_entity_id)
        ) as first_month_w_60_days_overdue_eor_invoices,
        case
            when
                is_bad_debt_60d = true
                and s.analysed_month
                = least_ignore_nulls(
                    date_trunc(month, pd.last_payment_date),
                    date_trunc(month, bcct.first_bad_tag_created_date),
                    date_trunc(month, first_month_w_60_days_overdue_eor_invoices)
                )
                then s.analysed_month
        end as first_month_w_bad_debt_60d,
        is_bad_debt_60d and first_month_w_bad_debt_60d is not null as is_target_row_60d
    from entity_monthly_analysis as s
        left join entity_details as ed
            on s.legal_entity_id = ed.legal_entity_id
        left join org_details as od
            on ed.organization_id = od.organization_id
        left join contract_details as cd
            on
                s.legal_entity_id = cd.client_legal_entity_id
                and s.analysed_month = cd.reporting_month
        left join eor_invoices_details as eid
            on
                s.legal_entity_id = eid.recipient_legal_entity_id
                and s.analysed_month = eid.issued_month
        left join creditsafe_details as csd
            on s.legal_entity_id = csd.legal_entity_id
        left join deposit_details as dd
            on
                s.legal_entity_id = dd.legal_entity_id
                and s.analysed_month >= dd.transacted_month
        left join bad_credit_control_tags as bcct
            on ed.organization_id = bcct.organization_id
        left join eor_debt_details as edd
            on
                s.legal_entity_id = edd.recipient_legal_entity_id
                and s.analysed_month = edd.reporting_month
        left join eor_debt_details_fallback as eddf
            on
                s.legal_entity_id = eddf.recipient_legal_entity_id
                and s.analysed_month = eddf.reporting_month
        left join payments_details as pd
            on ed.organization_id = pd.organization_id
        left join client_login_details as cld
            on ed.organization_id = cld.organization_id
        left join terminations_details as td
            on
                s.legal_entity_id = td.client_legal_entity_id
                and s.analysed_month = td.termination_created_month
        left join orgs_wo_tags_fallback_w_overdue_more_than_60_days as fb
            on s.legal_entity_id = fb.recipient_legal_entity_id
        left join country_risk_mapping as crm
            on ed.country_code = crm.country_code
        left join high_risk_industries as hri
            on ed.sic_number = hri.sic_code

    group by all
),

---------------------------------------------
--------------------Final--------------------
---------------------------------------------

final as (
    select
        unique_key,
        analysed_month,
        legal_entity_id,

        -- Enitity details
        count_eor_contracts_ever,

        -- Org details
        company_segment,

        -- Contract details 
        count_total_contracts_active,
        count_eor_contracts_active,
        count_cor_contracts_active,
        count_gp_contracts_active,
        count_peo_contracts_active,

        -- EOR invoices details
        avg_days_to_pay,
        count_paid_eor_invoices,
        count_overdue_eor_invoices,
        total_issued_eor_usd,
        total_overdue_eor_usd,
        pct_overdue_usd,
        pct_l6m_overdue_usd,


        -- Creditsafe details
        credit_score_cleaned,
        credit_limit_usd,
        has_insurance,

        -- Other features
        country_risk_value,
        is_high_risk_industry,

        -- Deposit details
        sum_deposit_amount_usd,
        avg_l6m_monthly_burn_usd,

        -- Bad tags
        is_bad_debt_60d,

        -- EOR debt details
        sum_eom_eor_debt_usd, -- debt approximation including before October 2024
        c_has_more_than_90_days_overdue_eor_invoices,
        c_has_more_than_60_days_overdue_eor_invoices,
        c_has_more_than_30_days_overdue_eor_invoices,
        c_has_more_than_15_days_overdue_eor_invoices,

        -- Payment details
        tenure_months,

        -- Terminations details
        count_contracts_w_terminations,

        -- Client details

        -- Custom entity debt status
        first_month_w_bad_debt_60d,
        is_target_row_60d
    from joins
)

select * from final
