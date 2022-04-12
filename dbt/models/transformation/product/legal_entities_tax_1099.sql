{{ config(
    materialized = "table",
    schema = "product",
    tags = ["hourly", "product"]
) }}

with exclude_report_total as (
	select
		hr.invoice_id,
		sum(hr.total) as exclude_amount
	from
		{{ ref('hourly_report_snapshot') }} as hr
	where
		hr.type in ('expense','withholding_tax','vat')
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
		-- not include fee, deel_fee, adjustment, exchange_fee
		coalesce(e.exclude_amount,0) as exclude_amount,
		i.currency_rates as rates,
	  	coalesce(contractor.company_data['personal']['taxResidence'],contractor.country) as contractor_tax_residence,
		coalesce(contractor.company_data['personal']['citizen']['value'],contractor.company_data['personal']['citizen']) as contractor_citizen
	from
		{{ ref('invoices_snapshot') }} i
		left join exclude_report_total as e
			on e.invoice_id = i.invoice_id
		left join {{ ref('contract_snapshot') }} as c
			on i.contract_id = c.contract_id
		left join {{ ref('profile_snapshot') }} as contractor
			on c.contractor_profile_id = contractor.profile_id
		left join {{ ref('legal_entities_snapshot') }} as le
			on c.client_legal_entity_id = le.legal_entity_id
	where
		i.status = 'paid'
		and i.paid_at between '2021-01-01' and '2022-01-01'
		and c.client_legal_entity_id is not null
		and (contractor.is_eor is null
			or not contractor.is_eor)
		and (contractor.is_employee is null
			or not contractor.is_employee)
		and (le.address['country'] = 'US')
),

invoice_tax_details as (
	select
		i.invoice_id,
		i.contractor_profile_id,
		i.legal_entity_id,
		i.year,
		case
		    when i.contract_currency = 'USD'
		    then coalesce((i.invoice_tax_total - i.exclude_amount),0)
		    else coalesce((i.invoice_tax_total - i.exclude_amount),0) / coalesce((rates['rates'][i.contract_currency])::float,1)
		    * coalesce((rates['rates']['USD'])::float,1) * (1 + coalesce((rates['risks']['USD'])::float,(rates['risk'])::float,0))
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
		round(sum(i.tax_amount_usd)::numeric,2) as yearly_tax_amount_usd
	from
		invoice_tax_details as i
	group by
		i.contractor_profile_id,
		i.legal_entity_id,
		year
),

tax1099_status as (
	select
		p.contractor_profile_id,
	    p.legal_entity_id,
	    p.year,
	    p.yearly_tax_amount_usd,
		tf.tax_form_id,
		tf.tax_form_type,
		t.tax_form_1099s_id,
		t.tax_form_status,
		case
		    when (t.tax_form_status::text ilike '%failed%') then 1
		    else 0
		end as is_failed
            --case when t.status::text ~*'failed' then 'failed' else t.status::text end status
	from
		pair as p
	left join {{ ref('tax_forms_snapshot') }} tf
        on tf.contractor_id = p.contractor_profile_id
		and tf.legal_entity_id = p.legal_entity_id
		and tf.deleted_at is null
	left join {{ ref('tax_form_1099s_snapshot') }} t
        on tf.tax_form_id = t.tax_form_id
		and tf.legal_entity_id is null
		and t.tax_year = 2021
		and t.deleted_at is null
    where
	    yearly_tax_amount_usd >= 600  ------------ TBD
),

le_status as (
    select
        s.legal_entity_id,
        case
            when max(s.is_failed)>0 then 'failed'
            when  ( array_contains( 'PDF_GENERATED'::variant, array_agg(distinct s.tax_form_status))) then 'waiting_for_client_submission'
            when  (array_size(array_agg(distinct s.tax_form_status)) = 1 and array_contains( 'SUBMITTED'::variant, array_agg(distinct s.tax_form_status))) then 'submitted'
            when  ( array_contains( 'SUBMITTED'::variant, array_agg(distinct s.tax_form_status))) then 'submitted_partially'
        else
            'Waiting for Client Submission / Invalid LE Details / Invalid W9'
        end as le_status,
        array_agg(distinct s.tax_form_status) as array_all_status
    from
        tax1099_status as s
    group by
        s.legal_entity_id
)

select
    le.legal_entity_id,
    le.name,
    le.organization_id,
    l.le_status,
    l.array_all_status
from
	le_status as l
	left join {{ ref('legal_entities_snapshot') }} as le
		on l.legal_entity_id = le.legal_entity_id





