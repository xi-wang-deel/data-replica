{{ config(
    materialized = "table",
    schema = "product",
    tags = ["daily", "product"]
) }}

with exclude_report_total as (
    select
        hr.invoice_id,
        sum(hr.total) as exclude_amount
    from
        {{ active_snapshot('hourly_report_snapshot') }} as hr
    where
        hr.type in ('expense', 'withholding_tax', 'vat')
    group by
        hr.invoice_id
),

invoice_details as (
    select
        extract(year from i.paid_at) as year,
        i.invoice_id,
        c.contractor_profile_id,
        c.client_legal_entity_id as legal_entity_id,
        c.currency as contract_currency,
        i.amount as invoice_tax_total,
        --not include fee, deel_fee, adjustment, exchange_fee
        coalesce(e.exclude_amount, 0) as exclude_amount,
        i.currency_rates as rates,
        coalesce(contractor.company_data['personal']['taxResidence'], contractor.country) as contractor_tax_residence,
        coalesce(contractor.company_data['personal']['citizen']['value'], contractor.company_data['personal']['citizen']) as contractor_citizen
    from
        {{ active_snapshot('invoices_snapshot') }} as i
        left join exclude_report_total as e
            on e.invoice_id = i.invoice_id
        left join {{ active_snapshot('contract_snapshot') }} as c
            on i.contract_id = c.contract_id
        left join {{ ref('stg_deel_public__profile') }} as contractor
            on c.contractor_profile_id = contractor.profile_id
        left join {{ active_snapshot('legal_entities_snapshot') }} as le
            on c.client_legal_entity_id = le.legal_entity_id
    where
        i.is_paid = true
        and i.paid_at between '2021-01-01' and '2022-01-01'
        and c.client_legal_entity_id is not null
        and (contractor.is_eor is null
            or not contractor.is_eor)
        and (contractor.is_employee is null
            or not contractor.is_employee)
        and le.address['country'] = 'US'
),

invoice_tax_details as (
    select
        i.invoice_id,
        i.contractor_profile_id,
        i.legal_entity_id,
        i.year,
        case
            when i.contract_currency = 'USD' then coalesce((i.invoice_tax_total - i.exclude_amount), 0)
            else coalesce((i.invoice_tax_total - i.exclude_amount), 0) / coalesce((rates['rates'][i.contract_currency])::float,1)
                * coalesce((rates['rates']['USD'])::float, 1) * (1 + coalesce((rates['risks']['USD'])::float, (rates['risk'])::float,0))
        end as tax_amount_usd
    from
        invoice_details as i
    where (contractor_tax_residence = 'US'
        or contractor_citizen = 'US')
),

pair as (
    select
        i.contractor_profile_id,
        i.legal_entity_id,
        i.year,
        round(sum(i.tax_amount_usd)::numeric, 2) as yearly_tax_amount_usd,
        round(sum(extra.tax_form_extra)::numeric, 2) as yearly_tax_extra_amount_usd
    from
        invoice_tax_details as i
        left join {{ active_snapshot('tax_form_extras_snapshot') }} extra
            on extra.contractor_id = i.contractor_profile_id
            and extra.legal_entity_id = i.legal_entity_id
            and extra.tax_year = i.year
    group by
        i.contractor_profile_id,
        i.legal_entity_id,
        i.year
)

select
    p.contractor_profile_id,
    p.legal_entity_id,
    le.name as legal_entity_name,
    p.year,
    p.yearly_tax_amount_usd,
    coalesce(p.yearly_tax_extra_amount_usd, 0) as yearly_tax_extra_amount_usd,
    p.yearly_tax_amount_usd + coalesce(p.yearly_tax_extra_amount_usd, 0) as yearly_tax_calculated_amount_usd,
    tf.tax_form_id,
    tf.tax_form_type,
    t.tax_form_1099s_id,
    t.tax_form_status,
    t.created_at as t1099_created_at,
    t.submitted_at as t1099_submitted_at,
    case
        when (t.tax_form_status::text ilike '%failed%') then 1
        else 0
    end as is_failed
        --case when t.status::text ~*'failed' then 'failed' else t.status::text end status
from
    pair as p
    left join {{ active_snapshot('tax_forms_snapshot') }} tf
        on tf.contractor_id = p.contractor_profile_id
        and tf.legal_entity_id = p.legal_entity_id
        and tf.deleted_at is null
    left join {{ active_snapshot('tax_form_1099s_snapshot') }} t
        on tf.tax_form_id = t.tax_form_id
        --and p.year = t.tax_year
        and tf.deleted_at is null
        and t.tax_year = p.year
        and t.deleted_at is null
    left join {{ active_snapshot('legal_entities_snapshot') }} as le
        on p.legal_entity_id = le.legal_entity_id
        and le.dbt_valid_to is null
where
    yearly_tax_calculated_amount_usd >= 600  ------------ TBD
