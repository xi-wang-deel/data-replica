-- int_invoice_attributes

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['hourly']
  )
}}

-- Adding logic to get contract type attributes for invoices in this model, to join whenever needed

with invoices as (
    select
        invoice_id,
        root_invoice_id,
        contract_id,
        description,
        type,
        is_parent_invoice
    from {{ ref('stg_deel_public__invoice') }}
),

shield_contracts as (
    select contract_id
    from {{ ref('stg_deel_public__shield_contracts') }}
),

contracts as (
    select
        c.contract_id,
        c.contract_oid,
        c.contractor_profile_id,
        c.client_profile_id,
        c.team_id,
        c.contract_type,
        c.contract_type_main,
        coalesce(scs.contract_id is not null, false) as is_contract_shielded
    from {{ ref('stg_deel_public__contract') }} as c
        left join shield_contracts as scs
            on c.contract_id = scs.contract_id
),

one_off_invoice as (
    select
        invoice_id,
        due,
        type
    from {{ ref('stg_deel_public__off_cycles') }}
),

-- Parent invoices
invoice_root_ids as (
    -- child invoices
    select
        root_invoice_id as parent_invoice_id,
        invoice_id
    from invoices
    where
        is_parent_invoice = false
        and parent_invoice_id is not null

    union all
    -- get parent id as root_invoice_id incase it has an associated payment_cycle
    select
        invoice_id as parent_invoice_id,
        invoice_id
    from invoices
    where is_parent_invoice = true
),

parent_invoice_due_dates as (
    select
        i.parent_invoice_id,
        min(coalesce(pc.due_at, oc.due)) as first_due_date,
        max(pc.due_at) as last_due_date
    from
        invoice_root_ids as i
        left join {{ ref('stg_deel_public__invoices_payment_cycles') }} as ipc
            on i.invoice_id = ipc.invoice_id
        left join {{ ref('stg_deel_public__payment_cycle') }} as pc
            on ipc.payment_cycle_id = pc.payment_cycle_id
        left join one_off_invoice as oc
            on i.invoice_id = oc.invoice_id
    group by 1
),

-- Child invoices
child_invoice_due_dates as (
    select
        i.invoice_id,
        min(coalesce(pc.due_at, oc.due)) as first_due_date,
        max(pc.due_at) as last_due_date
    from
        invoices as i
        left join {{ ref('stg_deel_public__invoices_payment_cycles') }} as ipc
            on i.invoice_id = ipc.invoice_id
        left join {{ ref('stg_deel_public__payment_cycle') }} as pc
            on ipc.payment_cycle_id = pc.payment_cycle_id
        left join one_off_invoice as oc
            on i.invoice_id = oc.invoice_id
    where i.is_parent_invoice = false
    group by 1
),

invoices_due_dates as (
    select
        i.*,
        coalesce(pidd.first_due_date, cidd.first_due_date) as first_due_date
    from invoices as i
        left join parent_invoice_due_dates as pidd
            on i.invoice_id = pidd.parent_invoice_id
        left join child_invoice_due_dates as cidd
            on i.invoice_id = cidd.invoice_id
),

deel_fees_related_contract_id as (
    select distinct
        i.invoice_id,
        i.contract_id,
        i.type,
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
        invoices as i
        left join contracts as cs
            on i.contract_id = cs.contract_id
    where i.contract_id in ('-207', '-208', '-214', '-215', '-217', '-221')
),

invoice_contract_type_attributes as (
    select
        i.invoice_id,
        i.contract_id,
        i.transformed_contract_oid,
        case
                when cs.contract_type in ('eor', 'eor_management_fee', 'eor_one_off_management_fee') then 'eor'
                when cs.contract_type in ('ongoing_time_based', 'pay_as_you_go_time_based', 'payg_milestones', 'payg_tasks') then cs.contract_type
                when cs.contract_type in ('gp_client_agreement', 'global_payroll') then 'global_payroll'

                when cs.contract_type in ('peo') then cs.contract_type
                else 'others'
            end as invoice_contract_type,
            case
                when cs_internal.contract_type in ('eor', 'eor_management_fee', 'eor_one_off_management_fee') then 'eor'
                when
                    cs_internal.contract_type in ('ongoing_time_based', 'pay_as_you_go_time_based', 'payg_milestones', 'payg_tasks')
                    then cs_internal.contract_type
                when cs_internal.contract_type in ('gp_client_agreement', 'global_payroll') then 'global_payroll'
                when cs_internal.contract_type in ('peo') then 'peo'
                else 'others'
            end as internal_invoice_contract_type,
            case
                when invoice_contract_type = 'others' and internal_invoice_contract_type != 'others' then internal_invoice_contract_type
                when internal_invoice_contract_type = 'others' and invoice_contract_type != 'others' then invoice_contract_type
                else 'others'
            end as final_invoice_contract_type,
            case
                when final_invoice_contract_type = 'eor' then 'eor'
                when final_invoice_contract_type = 'peo' then 'peo'
                when
                    final_invoice_contract_type in ('ongoing_time_based', 'pay_as_you_go_time_based', 'payg_milestones', 'payg_tasks')
                    and cs.is_contract_shielded = true or cs_internal.is_contract_shielded = true
                    then 'shd'
                when
                    final_invoice_contract_type in ('ongoing_time_based', 'pay_as_you_go_time_based', 'payg_milestones', 'payg_tasks')
                    and coalesce(cs.is_contract_shielded, false) = false and coalesce(cs_internal.is_contract_shielded, false) = false
                    then 'ic'
                when final_invoice_contract_type = 'global_payroll' and i.type in ('US_PAYROLL_FUNDING_STATEMENT', 'US_PAYROLL_FEE', 'US_PAYROLL')
                    then 'usp'
                when final_invoice_contract_type = 'global_payroll' and i.type not in ('US_PAYROLL_FUNDING_STATEMENT', 'US_PAYROLL_FEE', 'US_PAYROLL')
                    then 'gp'
                when i.type = 'HRIS_SERVICE_AGREEMENT' then 'dhr'
                when i.type in ('PEO', 'PEO_FUNDING_STATEMENT') then 'peo'
                else final_invoice_contract_type
            end as primary_product_code,
            idd.first_due_date
    from deel_fees_related_contract_id as i
        left join contracts as cs_internal
            on i.transformed_contract_oid = cs_internal.contract_oid
        left join contracts as cs
            on i.contract_id = cs.contract_id
        left join invoices_due_dates as idd
            on i.invoice_id = idd.invoice_id
),

final as (
    select
        -- IDs
        invoice_id,
        contract_id,
        transformed_contract_oid,

        -- Strings
        invoice_contract_type,
        internal_invoice_contract_type,
        final_invoice_contract_type,
        primary_product_code,

        -- Numerics

        -- Booleans

        -- Dates
        first_due_date

        -- Timestamps

        -- Semi-structured data
    from invoice_contract_type_attributes
)

select *
from final
