-- rpt_sales_crediting_bookings.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ["hourly"]
) }}

/*=========================================================================================================
  OF BOOKINGS CREDITING MODEL OVERHAUL
  AUTHOR: JULIANO GARCIA
=========================================================================================================*/

-- Importing CTEs Section
with
fact_invoices as (select * from {{ ref('fact_invoices') }}),

dim_organization as (select * from {{ ref('dim_organization') }}),

salesforce_users as (select * from {{ ref('salesforce_users') }}),

stg_salesforce_deel__opportunities_daily as (select * from {{ ref('stg_salesforce_deel__opportunities_daily') }}),

prepaid_billing_client_contracts as (select * from {{ source('deel_public','prepaid_billing_client_contracts') }}),

prepaid_billing_order_cost as (select * from {{ source('deel_public','prepaid_billing_order_cost') }}),

prepaid_billing_periods as (select * from {{ source('deel_public','prepaid_billing_periods') }}),

salesforce_opportunity as (select * from {{ source('salesforce','opportunity') }}),

salesforce_quote as (select * from {{ source('salesforce','quote') }}),

salesforce_quote_line_item as (select * from {{ source('salesforce','quote_line_item') }}),

salesforce_product_2 as (select * from {{ source('salesforce','product_2') }}),

sale_exception_requests as (select * from {{ source('deel_public','sale_exception_requests') }}),

hris_profiles as (select * from {{ source('deel_public','hris_profiles') }}),

hris_profile_static as (select * from {{ source('deel_public','hris_profile_static') }}),

sfdc_sign_date as ( -- Gets the signature date - Uses daily snapshots for fallback
    select
        od.id as opportunity_id,
        coalesce(min(so.signed_contract_date_c), min(od.partition_date)) as signed_date
    from stg_salesforce_deel__opportunities_daily as od
        left join salesforce_opportunity as so
            on od.id = so.id
    where od.deal_room_status_c = 'WON'
    group by 1
),

sfdc_of_line_items as ( -- Gets the quote line items for all syncing OFs
    select
        qo.opportunity_id,
        qo.id as quote_id,
        ql.product_2_id,

        qo.quote_number,
        qo.name as quote_name,
        qo.dh_quote_status_c as quote_status,
        -- coalesce(regexp_replace(ql.year_c, '[^0-9]', ''), 1) as year,
        case
            when ql.year_c is not null
                then regexp_replace(ql.year_c, '[^0-9]')
            when pr.product_code in ('ESU', 'Parallel Payroll Fee', 'PAY-SU', 'PAY-OB', 'Managed HR')
                then 1
            else 0
        end as year,
        pr.product_code,
        pr.name as product_name,
        case
            when
                pr.product_code in (
                    'GP End of the Year Report',
                    'Loyalty Credit',
                    'MOB-SA',
                    'PEO Implementation Fee',
                    'Franchise Registration Setup & Service Fee',
                    'Payroll Registration Setup & Service Fee'
                )
                then null
            when pr.product_code in ('EOR', 'MOB-EOR')
                then 'EOR'
            when pr.product_code = 'IC'
                then 'CONTRACTOR'
            when pr.product_code in ('SHD', 'SHD-A', 'SHA_A')
                then 'SHIELD'
            when pr.product_code in ('ESU', 'ESU-L', 'Parallel Payroll Fee', 'PAY-SU', 'PAY-OB', 'GP', 'Managed HR', 'PRC', 'PTF', 'UK Payroll')
                then 'GP'
            when pr.product_code in ('PEO-T1', 'PEO-T2')
                then 'PEO'
            when pr.product_code = 'IC-P'
                then 'PREMIUM'
            when pr.product_code = 'USP'
                then 'US_PAYROLL'
            when pr.product_code = 'ENG'
                then 'ENGAGE'
            else 'OTHER'
        end as product,

        ql.quantity,
        ql.total_price

    from salesforce_quote as qo
        left join salesforce_quote_line_item as ql
            on
                qo.id = ql.quote_id
                and not ql.is_deleted
                and not ql._fivetran_deleted
        left join salesforce_product_2 as pr
            on
                ql.product_2_id = pr.id
                and not ql.is_deleted
                and not ql._fivetran_deleted
    where
        not (qo.is_deleted or qo._fivetran_deleted)
        and qo.is_syncing
),

sfdc_opp_yearly as ( -- Aggregates the OF to yearly level pivoting the product totals to join with admin
    select
        opportunity_id,
        quote_id,
        quote_number,
        quote_name,
        year,
        sum(iff(product = 'EOR', total_price, null)) as eor,
        sum(iff(product = 'CONTRACTOR', total_price, null)) as contractor,
        sum(iff(product = 'SHIELD', total_price, null)) as shield,
        sum(iff(product = 'PEO', total_price, null)) as peo,
        sum(iff(product = 'US_PAYROLL', total_price, null)) as us_payroll,
        sum(iff(product = 'GP', total_price, null)) as gp,
        sum(iff(product = 'PREMIUM', total_price, null)) as premium,
        sum(iff(product = 'ENGAGE', total_price, null)) as engage,
        sum(iff(product = 'OTHER', total_price, null)) as other
    from sfdc_of_line_items
    where product is not null
    group by all
),

admin_prepaid_contract_periods as ( -- Retrieves all prepaid contracts from admin, linearizing the yearly product amounts
    select
        cc.organization_id,
        cc.id as prepaid_billing_client_contract_id,
        cc.sync_reference,
        bp.id as period_id,
        cc.status as contract_status,
        cc.billing_frequency,
        cc.created_at as contract_created_at,
        cc.start_date::date as contract_start_date,
        cc.end_date::date as contract_end_date,
        datediff('year', cc.start_date, cc.end_date) as contract_lenth_years,
        floor(datediff('month', cc.start_date::date, bp.start_date::date) / 12 + 1) as year,
        dense_rank() over (partition by cc.id order by bp.start_date) as period,
        bp.start_date::date as period_start_date,
        bp.end_date::date as period_end_date,
        bp.invoice_id,
        fi.status as invoice_status,
        fi.issued_at as invoice_issued_at,
        fi.paid_at as invoice_paid_at,

        nullif(round(div0(oc.cost_amount_eor, cc.prepaid_amount_total) * fi.amount_usd, 2), 0) as eor,
        nullif(round(div0(oc.cost_amount_contractor, cc.prepaid_amount_total) * fi.amount_usd, 2), 0) as contractor,
        nullif(round(div0(oc.cost_amount_shield, cc.prepaid_amount_total) * fi.amount_usd, 2), 0) as shield,
        nullif(round(div0(oc.cost_amount_peo, cc.prepaid_amount_total) * fi.amount_usd, 2), 0) as peo,
        nullif(round(div0(oc.cost_amount_us_payroll, cc.prepaid_amount_total) * fi.amount_usd, 2), 0) as us_payroll,
        nullif(round(div0(oc.cost_amount_global_payroll, cc.prepaid_amount_total) * fi.amount_usd, 2), 0) as gp,
        nullif(round(div0(oc.cost_amount_premium, cc.prepaid_amount_total) * fi.amount_usd, 2), 0) as premium,
        nullif(round(div0(0, cc.prepaid_amount_total) * fi.amount_usd, 2), 0) as engage, -- So far there's no ENGAGE product in Admin (all falls in OTHER) by RevOps need that from SFDC
        nullif(round(div0(oc.cost_amount_other, cc.prepaid_amount_total) * fi.amount_usd, 2), 0) as other

    from prepaid_billing_client_contracts as cc
        left join prepaid_billing_order_cost as oc
            on
                cc.id = oc.prepaid_billing_client_contract_id
                and not oc._fivetran_deleted
        left join prepaid_billing_periods as bp
            on
                cc.id = bp.prepaid_billing_client_contract_id
                and not bp._fivetran_deleted
        left join fact_invoices as fi
            on bp.invoice_id = fi.invoice_id
),

admin_contracts_yearly as ( -- Aggregates admin to year level so we can join with yearly SFDC quote line items
    select
        organization_id,
        prepaid_billing_client_contract_id,
        sync_reference,
        contract_status,
        billing_frequency,
        contract_created_at,
        contract_start_date,
        contract_end_date,
        contract_lenth_years,
        year,
        min(iff(invoice_status != 'failed', invoice_paid_at, null)) as first_payment_at,
        sum(eor) as eor,
        sum(contractor) as contractor,
        sum(shield) as shield,
        sum(peo) as peo,
        sum(us_payroll) as us_payroll,
        sum(gp) as gp,
        sum(premium) as premium,
        sum(engage) as engage,
        sum(other) as other
    from admin_prepaid_contract_periods
    group by all
),

sfdc_admin_contracts_yearly as ( -- Joins SFDC to Admin, SFDC being the preferable source for product amounts
    select
        ad.organization_id,
        ad.prepaid_billing_client_contract_id,
        coalesce(ad.sync_reference, sf.opportunity_id) as opportunity_id,
        ad.contract_status,
        ad.billing_frequency,

        ad.contract_start_date,
        ad.contract_end_date,
        sd.signed_date,
        ad.contract_created_at,
        ad.first_payment_at,

        iff(sf.opportunity_id is not null, 'SFDC', 'ADMIN') as amount_source,

        ad.contract_lenth_years,
        ad.year,
        iff(sf.opportunity_id is not null, sf.eor, ad.eor) as eor,
        iff(sf.opportunity_id is not null, sf.contractor, ad.contractor) as contractor,
        iff(sf.opportunity_id is not null, sf.shield, ad.shield) as shield,
        iff(sf.opportunity_id is not null, sf.peo, ad.peo) as peo,
        iff(sf.opportunity_id is not null, sf.us_payroll, ad.us_payroll) as us_payroll,
        iff(sf.opportunity_id is not null, sf.gp, ad.gp) as gp,
        iff(sf.opportunity_id is not null, sf.premium, ad.premium) as premium,
        iff(sf.opportunity_id is not null, sf.engage, ad.engage) as engage,
        iff(sf.opportunity_id is not null, sf.other, ad.other) as other

    from admin_contracts_yearly as ad
        left join sfdc_opp_yearly as sf
            on
                ad.sync_reference = sf.opportunity_id
                and ad.year = sf.year
        left join sfdc_sign_date as sd
            on ad.sync_reference = sd.opportunity_id
),

sfdc_admin_unpivot_products as ( -- Unpivots SFDC+Admin to get to Contract/ Year / Product level
    select *
    from sfdc_admin_contracts_yearly
        unpivot (amount_usd for product in (eor, contractor, shield, peo, us_payroll, gp, premium, engage, other))
),

pivot_year as ( -- Pivots the year field to get to Contract / Product level
    select
        organization_id,
        prepaid_billing_client_contract_id,
        opportunity_id,
        contract_status,
        billing_frequency,
        product,

        contract_start_date,
        contract_end_date,
        signed_date,
        contract_created_at,
        min(first_payment_at) as first_payment_at,

        amount_source,

        sum(iff(year = 1, amount_usd, null)) + coalesce(sum(iff(year = 0, amount_usd / contract_lenth_years, null)), 0) as year_1,
        sum(iff(year = 2, amount_usd, null)) + coalesce(sum(iff(year = 0, amount_usd / contract_lenth_years, null)), 0) as year_2,
        sum(iff(year = 3, amount_usd, null)) + coalesce(sum(iff(year = 0, amount_usd / contract_lenth_years, null)), 0) as year_3,
        sum(iff(year = 4, amount_usd, null)) + coalesce(sum(iff(year = 0, amount_usd / contract_lenth_years, null)), 0) as year_4,
        sum(iff(year = 5, amount_usd, null)) + coalesce(sum(iff(year = 0, amount_usd / contract_lenth_years, null)), 0) as year_5
    from sfdc_admin_unpivot_products
    group by all
),

core_specialist_double_credit as ( -- Duplicates the records for the Speciliast AE crediting
    select
        'CORE' as crediting_owner_type,
        *
    from pivot_year

    union all

    select
        'SPECIALIST' as crediting_owner_type,
        *
    from pivot_year
    where product in ('GP', 'US_PAYROLL', 'PEO', 'ENGAGE')
),

crediting_buckets as ( -- Defines the Crediting buckets for each organization
    select
        organization_id,
        first_payment_or_deposit::date as bucket_start,
        coalesce(
            dateadd('day', -1, lag(first_payment_or_deposit::date) over (partition by organization_id order by paid_month desc)),
            current_date
        ) as bucket_end
    from (
        select
            organization_id,
            paid_month,
            first_payment_or_deposit,
            datediff(
                'day',
                lag(last_payment_or_deposit) over (partition by organization_id order by paid_month),
                first_payment_or_deposit
            ) as days_since_last_payment_or_deposit
        from (
            select
                organization_id,
                date_trunc('month', paid_at::date) as paid_month,
                min(paid_at) as first_payment_or_deposit,
                max(paid_at) as last_payment_or_deposit
            from fact_invoices
            where
                type in ('PAYMENT', 'EOR_DEPOSIT', 'SHIELD_DEPOSIT', 'GP_DEPOSIT_STATEMENT')
                and paid_at is not null
                and status != 'failed'
                and is_parent_invoice = false
            group by 1, 2
        )
        qualify
            days_since_last_payment_or_deposit >= 180
            or days_since_last_payment_or_deposit is null
    )
),

original as ( -- Joins with dim_org and SFDc Opp & Users to make the crediting owner assignment -- Ignores exceptions
    select
        row_number() over (order by dc.contract_created_at, dc.prepaid_billing_client_contract_id, dc.product, dc.crediting_owner_type) as id,
        to_varchar(date_trunc('month', iff(dc.crediting_owner_type = 'CORE', dc.first_payment_at::date, dc.contract_created_at::date)), 'yyyy-MM')
            as crediting_month,
        do.account_id,
        do.account_name as company_name,
        dc.crediting_owner_type,
        case
            when dc.crediting_owner_type = 'CORE'
                then od.owner_id
            when dc.crediting_owner_type = 'SPECIALIST' and dc.product in ('GP', 'US_PAYROLL')
                then so.global_payroll_account_owner_c
            when dc.crediting_owner_type = 'SPECIALIST' and dc.product = 'PEO'
                then so.peo_solutions_consultant_c
            when dc.crediting_owner_type = 'SPECIALIST' and dc.product = 'ENGAGE'
                then so.deel_hr_account_owner_c
        end as original_credited_owner_id,
        dc.organization_id,
        dc.prepaid_billing_client_contract_id as prepaid_contract,
        dc.opportunity_id,
        dc.contract_status,
        dc.billing_frequency,
        dc.product,
        dc.amount_source,

        -- iff(dc.crediting_owner_type = 'CORE', do.first_payment_date_including_deposits, null) as crediting_window_start,
        iff(dc.crediting_owner_type = 'CORE', cb.bucket_start, null) as crediting_window_start,
        case
            when dc.crediting_owner_type = 'SPECIALIST'
                then null
            when ua.segment in ('ENT', 'STRATEGIC', 'ENT;MM;SMB')
                then dateadd(day, 180, crediting_window_start)
            when ua.segment in ('MM', 'MM;SMB')
                then dateadd(day, 120, crediting_window_start)
            when
                ua.segment = 'SMB'
                and upper(ua.team) in (
                    'SALES NAM',
                    'SALES UKI',
                    'SALES DACH',
                    'SALES NORDICS',
                    'SALES FRANCE',
                    'SALES ISRAEL & UAE',
                    'SALES KOREA',
                    'SALES CHINA',
                    'SALES HONG KONG',
                    'SALES ANZ'
                )
                then dateadd(day, 60, crediting_window_start)
            when ua.segment in ('SMB', 'Scale')
                then dateadd(day, 90, crediting_window_start)
        end as crediting_window_end,

        dc.contract_start_date,
        dc.contract_end_date,
        dc.signed_date::date as signed_date,
        dc.contract_created_at,
        dc.first_payment_at,
        case
            when dc.crediting_owner_type = 'CORE' then dc.first_payment_at::date
            when dc.crediting_owner_type = 'SPECIALIST' then dc.contract_created_at::date
        end as credit_at,

        dc.year_1,
        dc.year_2,
        dc.year_3,
        dc.year_4,
        dc.year_5,

        ua.segment,
        ua.region,
        ua.sub_region,

        case
            when dc.crediting_owner_type = 'SPECIALIST' then 'Specialist'
            when crediting_window_end is null then null
            when credit_at <= crediting_window_end then 'New'
            else 'Expansion'
        end as credit_status

    from core_specialist_double_credit as dc
        left join dim_organization as do
            on dc.organization_id = do.organization_id
        left join salesforce_opportunity as so
            on dc.opportunity_id = so.id
        left join stg_salesforce_deel__opportunities_daily as od
            on
                so.id = od.id
                and od.partition_date = dc.first_payment_at::date
        left join salesforce_users as ua
            on ua.user_id = original_credited_owner_id
        left join crediting_buckets as cb
            on
                dc.organization_id = cb.organization_id
                and dc.first_payment_at::date >= cb.bucket_start
                and dc.first_payment_at::date <= cb.bucket_end
),

greatest_exception as ( -- Support CTE to deduplicate exception requests in case more than 1 for each org
    select *
    from sale_exception_requests
    where deal_type = 'BOOKINGS'
    qualify row_number() over (partition by organization_id order by exception_days desc) = 1
),

deelhr_manager as ( -- Support CTE to get the assigned manager in DeelHR for each worker
    select
        hp.work_email,
        manager_information.work_email as manager_email,
        hps.job_title
    from hris_profiles as hp
        left join hris_profile_static as hps
            on hp.id = hps.hris_profile_id
        inner join hris_profiles as manager_information
            on hps.direct_manager_id = manager_information.id
    where
        hp.organization_id = 3536
        and hp.work_email is not null
    qualify row_number() over (partition by hp.work_email order by hp.created_at desc) = 1
),

final as ( -- Adds crediting window exception rules
    select
        o.id,
        o.crediting_month,
        o.account_id,
        o.company_name,
        o.crediting_owner_type,
        case
            when e.exception_days is null
                then o.original_credited_owner_id
            when
                o.crediting_owner_type = 'CORE'
                and o.credit_at::date > o.crediting_window_end
                and o.credit_at::date <= dateadd('day', e.exception_days, o.crediting_window_end)
                then coalesce(d.owner_id, o.original_credited_owner_id)
            else o.original_credited_owner_id
        end as credited_owner_id,
        -- o.credited_owner_id,
        o.organization_id,
        o.prepaid_contract,
        o.opportunity_id,
        o.contract_status,
        o.billing_frequency,
        o.product,
        o.amount_source,
        o.crediting_window_start,
        o.crediting_window_end,
        o.contract_start_date,
        o.contract_end_date,
        o.signed_date,
        o.contract_created_at,
        o.first_payment_at,
        o.credit_at,
        o.year_1,
        o.year_2,
        o.year_3,
        o.year_4,
        o.year_5,
        s.segment,
        s.region,
        s.sub_region,
        s.name as credited_owner_name,
        s.email as credited_owner_email,
        s.manager as credited_owner_manager_sfdc,
        m.manager_email as credited_owner_manager_email_deelhr,
        m.job_title as credited_owner_job_title,
        case
            when e.exception_days is null
                then o.credit_status
            when o.crediting_owner_type = 'CORE' and o.credit_at::date <= dateadd('day', e.exception_days, o.crediting_window_end)
                then 'New'
            else 'Expansion'
        end as credit_status,
        case
            when e.exception_days is null
                then false
            when
                o.crediting_owner_type = 'CORE'
                and o.credit_at::date > o.crediting_window_end
                and o.credit_at::date <= dateadd('day', e.exception_days, o.crediting_window_end)
                then true
            else false
        end as is_window_exception,
        e.exception_days as requested_exception_days

    from original as o
        left join greatest_exception as e
            on
                o.organization_id = e.organization_id
        left join stg_salesforce_deel__opportunities_daily as d
            on
                o.opportunity_id = d.id
                and o.crediting_window_end::date = d.partition_date
        left join salesforce_users as s
            on credited_owner_id = s.user_id
        left join deelhr_manager as m
            on s.email = m.work_email
)

select * from final
