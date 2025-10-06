-- rpt_us_clients

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['daily']
) }}

with payment_statements as (
    select
        ps.recipient_legal_entity_id,
        sum(iff(ps.payment_amount_usd >= iff(ps.payment_method_type = 'push', 250000, 2500000), 1, 0)) as payments_exceeded_limits,
        sum(iff(ps.payment_method_type = 'push', ps.payment_amount_usd, 0)) as sum_push_payment_amount,
        sum(iff(ps.payment_method_type != 'push', ps.payment_amount_usd, 0)) as sum_ach_payment_amount
    from {{ ref('dim_payment_statements') }} as ps
        left join {{ ref('stg_deel_client_payments__payment_statement_transactions') }} as pst
            on ps.invoice_id = pst.payment_statement_id
    where
        ps.paid_at::date between dateadd('day', -90, current_date) and current_date
        and (
            ps.beneficiary_details['provider']::text = 'alviere'
            or ps.payment_method = 'alviere_ach'
            or (ps.payment_method = 'ach' and pst.payment_method_vendor = 'ALVIERE')
        )
        and ps.type != 'REFUND_STATEMENT'
        and ps.status in ('paid', 'processing')
    group by 1
),

invoices_last_3_months as (
    select
        recipient_legal_entity_id,
        contract_id,
        sum(amount_usd) as sum_amount_usd
    from {{ ref('dim_child_invoices') }}
    where paid_at::date between dateadd('day', -90, current_date) and current_date
    group by all
),

ubo as (
    select distinct co.legal_entity_id
    from
        {{ ref('fact_cdd_core') }} as co
        inner join {{ ref('stg_deel_cdd__cdd_users') }} as us
            on co.cdd_core_id = us.cdd_core_id
    where contains(us.responsibilities, 'owner')
),

-- entities that have used bank transfer
invoice_payment_methods as (
    select distinct recipient_legal_entity_id
    from {{ ref('dim_child_invoices') }} as i
    where i.status in ('paid', 'processing')
        and payment_method = 'bank_transfer'
),

final as (
    select
        dim_organization.organization_id,
        dim_organization.name as organization_name,
        dim_legal_entity.legal_entity_id,
        dim_legal_entity.legal_entity_name as legal_entity_name,
        dim_legal_entity.postal_address_street,
        dim_legal_entity.postal_address_city,
        dim_legal_entity.postal_address_province,
        dim_legal_entity.postal_address_country,

        dim_legal_entity.sic_number,
        dim_legal_entity.industry,
        case
            when dim_legal_entity.vat_id is null or dim_legal_entity.vat_id = '' then 'not_informed'
            when (
                dim_legal_entity.vat_id = '00-0000000'
                or dim_legal_entity.vat_id = '000000000'
                or dim_legal_entity.vat_id = '12-3456789'
                or dim_legal_entity.vat_id = '123456789'
            ) then 'dummy'
            when
                not regexp_like(dim_legal_entity.vat_id, '^[0-9]{2}-[0-9]{7}$') and not regexp_like(dim_legal_entity.vat_id, '^[0-9]{9}$')
                then 'likely_invalid'
            else 'likely_valid'
        end as ein_status,
        dim_legal_entity.vat_id as ein,
        ubo.legal_entity_id is not null as has_ubo,

        case
            when
                client_wallets.account_type = 'BUSINESS_CONTRACTOR'
                and client_wallets.status in ('ACTION_REQUIRED', 'CREATED_BUSINESS') then 'wallet_created'
            when
                client_wallets.account_type = 'BUSINESS_CONTRACTOR'
                and client_wallets.status = 'ACTIVE'
                and not client_wallets.is_wallet_enabled then 'wallet_active'
            when
                client_wallets.account_type = 'BUSINESS_CONTRACTOR'
                and client_wallets.status = 'ACTIVE'
                and client_wallets.is_wallet_enabled then 'wallet_enabled'
            else 'no_wallet'
        end as wallet_status,
        dim_legal_entity.registration_number as duns,
        cdd.status as cdd_status,
        cdd.type as cdd_type,
        ipm.recipient_legal_entity_id is not null as has_used_bank_transfer,

        -- contract counts
        dim_legal_entity.count_total_contracts_active,
        dim_legal_entity.count_eor_contracts_active,
        dim_legal_entity.count_milestone_contracts_active,
        dim_legal_entity.count_fixed_contracts_active,
        dim_legal_entity.count_payg_contracts_active,
        dim_legal_entity.count_shielded_contracts_active,
        dim_legal_entity.count_hris_contracts_active,
        dim_legal_entity.count_gp_contracts_active,
        dim_legal_entity.count_peo_contracts_active,
        dim_legal_entity.count_total_contracts_active_w_work_visa,
        dim_legal_entity.count_total_contracts_active_w_premium,
        dim_legal_entity.count_eor_contracts_active_with_mobility,
        dim_legal_entity.count_hourly_eor_contracts_active,
        dim_legal_entity.count_usp_contracts_active,
        dim_legal_entity.count_hris_not_lw_contracts_active,

        count(distinct dim_contracts.worker_profile_id) as total_active_contractors,
        sum(iff(dim_contracts.employment_country = 'US', 1, 0)) as total_active_us_contractors,
        sum(iff(dim_contracts.employment_country != 'US', 1, 0)) as total_active_non_us_contractors,
        count(distinct wallets.profile_id) as total_usc_wallet_enabled,

        payment_statements.recipient_legal_entity_id is not null as is_active_in_alviere,
        coalesce(payment_statements.payments_exceeded_limits > 0, false) as is_exceeding_alviere_limits,
        coalesce(payment_statements.sum_push_payment_amount, 0) as alviere_push_payment_amount,
        coalesce(payment_statements.sum_ach_payment_amount, 0) as alviere_ach_payment_amount,

        round(sum(dim_child_invoices.amount_usd), 2) as upcoming_usc_payment,
        round(sum(invoices_last_3_months.sum_amount_usd), 2) as usc_last_3_months_amount

    from {{ ref('dim_contracts') }}
        left join {{ ref('dim_legal_entity') }}
            on dim_contracts.client_legal_entity_id = dim_legal_entity.legal_entity_id
        left join {{ ref('dim_organization') }}
            on dim_legal_entity.organization_id = dim_organization.organization_id
        left join payment_statements
            on dim_legal_entity.legal_entity_id = payment_statements.recipient_legal_entity_id
        left join {{ ref('dim_child_invoices') }}
            on
                dim_contracts.contract_id = dim_child_invoices.contract_id
                and dim_child_invoices.status = 'pending'
        left join {{ ref('wallets') }}
            on
                dim_contracts.worker_profile_id = wallets.profile_id
                and wallets.status = 'ACTIVE'
        left join invoices_last_3_months
            on
                dim_legal_entity.legal_entity_id = invoices_last_3_months.recipient_legal_entity_id
                and dim_contracts.contract_id = invoices_last_3_months.contract_id
        left join ubo
            on dim_legal_entity.legal_entity_id = ubo.legal_entity_id
        left join {{ ref('client_wallets') }}
            on dim_contracts.client_legal_entity_id = client_wallets.legal_entity_id
        left join {{ ref('int_cdd_core') }} as cdd
            on dim_legal_entity.legal_entity_id = cdd.legal_entity_id
        left join invoice_payment_methods as ipm
            on dim_contracts.client_legal_entity_id = ipm.recipient_legal_entity_id

    where
        dim_contracts.contract_type_main = 'ic'
        and (dim_contracts.is_active_now or dim_contracts.status = 'in_progress')
        and dim_legal_entity.postal_address_country = 'US'

    group by all
)

select *
from final
