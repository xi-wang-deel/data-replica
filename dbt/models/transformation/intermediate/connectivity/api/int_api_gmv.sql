-- int_api_gmv.sql
{{
  config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['bi_daily']
  )
}}

/* GMV specific API requests */
with requests as (

    select
        request_id,
        organization_id,
        resource_id,
        iff(resource = 'timesheets', resource_id, null) as hourly_report_id,
        contract_oid,
        resource as api_resource,
        api_version,
        api_service,
        request_type,
        raw_endpoint as api_endpoint,
        is_contract_created,
        resource_amount as amount_usd,
        iff(resource = 'timesheets', resource_quantity, null) as timesheet_hours,
        requested_at
    from {{ ref('int_api_logs_unioned') }}
    where
        is_success = true
        and method = 'post'
        /* endpoint must end with the resources below */
        and (
            api_endpoint like any ('%off-cycle-payments', '%tasks', '%milestones', '%invoice-adjustments', '%adjustments', '%timesheets')
            or is_contract_created = true
        )

),

/* timesheets GMV from hourly_report */
timesheets as (

    select
        hourly_report_id,
        status,
        amount as timesheet_hours,
        total_usd
    from {{ ref('int_hourly_report') }}
    where
        status != 'declined'
        and type = 'work'

),

-- Extracting the related contract oid from invoices for Deel Fees
deel_fees_related_contract_id as (
    select distinct
        i.invoice_id,
        case
            when
                i.contract_id in ('-207', '-208')
                then substring(i.description, position('for contract', i.description) + 13, position('for contract', i.description) + 21)
        end as saas_fees_contract_oid,
        case
            when
                i.contract_id in ('-214')
                then substring(i.description, position('for contract', i.description) + 13, position('for contract', i.description) + 21)
        end as equipment_fees_contract_oid,
        case
            when
                i.contract_id in ('-215')
                then substring(i.description, position('for contract', i.description) + 13, position('for contract', i.description) + 21)
        end as dpa_fees_contract_oid,
        case
            when
                i.contract_id in ('-217')
                then substring(i.description, position('from Payment', i.description) + 14, position('from Payment', i.description) + 21)
        end as outstanding_balance_payment_id,
        case
            when
                i.contract_id in ('-221')
                then substring(i.description, position('for contract', i.description) + 13, position('for contract', i.description) + 21)
        end as premium_fees_contract_oid,

        coalesce(saas_fees_contract_oid, equipment_fees_contract_oid, dpa_fees_contract_oid, premium_fees_contract_oid, cs.contract_oid)
            as transformed_contract_oid
    from
        {{ ref('stg_deel_public__invoice') }} as i
        left join {{ ref('stg_deel_public__contract') }} as cs
            on i.contract_id = cs.contract_id
    where i.contract_id in ('-207', '-208', '-214', '-215', '-217', '-221')
),

invoices as (

    select
        i.contract_id,
        df.transformed_contract_oid as contract_oid,
        i.issued_at as invoice_issued_at,
        sum(i.amount_usd) as total_usd
    from {{ ref('int_child_invoices') }} as i
        left join deel_fees_related_contract_id as df
            on i.invoice_id = df.invoice_id
    where
        i.status in ('paid', 'processing')
        and i.type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
        and (i.contract_id not in ('-223', '-200') and i.contract_id is not null)
        and i.issued_at is not null
    group by 1, 2, 3

),

/* contracts GMV from invoices */
contracts as (

    select
        contracts.contract_id,
        contracts.contract_oid,
        contracts.status as contract_status,
        invoices.invoice_issued_at,
        invoices.total_usd
    from invoices
        inner join {{ ref('int_contracts') }} as contracts -- joining to contracts to get contract_oid's
            on invoices.contract_id = contracts.contract_id

),

joined as (

    select
        requests.*,
        case
            when timesheets.hourly_report_id is not null then timesheets.total_usd
            when requests.is_contract_created = true then contracts.total_usd
            else requests.amount_usd
        end as gmv,
        coalesce(round(gmv, 2), 0) as gmv_amount_usd_filled,

        /* some contracts don't have invoices issued,
        because contract is not completed, e.g. status is in_progress or waiting_for_contractor_sign
        or no invoice paid/processed yet,
        hence, coalescing invoice_issued_at to requested_at */
        iff(
            requests.api_resource = 'contracts', coalesce(contracts.invoice_issued_at, requests.requested_at),
            requests.requested_at
        )::timestamp as processed_at

    from requests
        left join timesheets on requests.hourly_report_id = timesheets.hourly_report_id
        left join contracts on requests.contract_oid = contracts.contract_oid and requests.is_contract_created = true

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['request_id', 'organization_id', 'processed_at']) }} as unique_key,
        request_id,
        organization_id,
        resource_id,
        hourly_report_id,
        contract_oid,
        api_resource,
        api_version,
        api_service,
        request_type,
        api_endpoint,
        gmv_amount_usd_filled as gmv_amount_usd,
        processed_at
    from joined

)

select *
from final
