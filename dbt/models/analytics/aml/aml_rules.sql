{{ config(
    materialized = 'incremental',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'aml',
    tags = ['daily'],
    enabled = false,
) }}

-- this model is disabled with Anthony's approval on 2023-09-15

with payments as (
    select distinct
        method_id,
        profile_id,
        verify_attempts,
        updated_at
    from
        {{ ref('deel_payment_methods_snapshot') }}
    where
        verify_attempts > 0
        and profile_id is not null
),

top_ups as (
    select
        profile_id,
        updated_at,
        concat(
            ifnull(payment_method::text, ''),
            ifnull(payload['last4']::text, ''),
            ifnull(payload['country']::text, ''),
            ifnull(payload['currency']::text, ''),
            ifnull(payload['email']::text, ''),
            ifnull(payload['id']::text, '')
        ) as payment_id
    from 
        {{ active_snapshot('deel_payment_methods_snapshot') }}
    where profile_id is not null
),

profile_changes as (
    select
        id as profile_id,
        email,
        dob,
        is_own_shareholder,
        company['type']::text as company_type,
        company['legalCompanyName']::text as company_name,
        company['shareholders'] as shareholders,
        updated_at,
        dbt_valid_from as valid_from
    from {{ ref('deel_public__profile_snapshot') }}
    qualify row_number() over (
        partition by 
            id,
            email,
            dob,
            is_own_shareholder,
            company['type']::text,
            company['legalCompanyName']::text,
            company['shareholders']
        order by
            dbt_valid_from
    ) = 1
),
    
trasaction_hist as (
    select
        profile_id,
        amount_local_currency,
        transaction_currency,
        created_at::date as created_date,
        count(*) as trans_count
    from
        {{ ref('fact_transactions') }}
    where 
        profile_id > 0
        and amount_local_currency > 0
        {% if is_incremental() %}
        and created_at::date >= (select dateadd(d, -7, max(created_at::date)) as v from {{ this }})
        {% endif %}
    group by 1, 2, 3, 4
),

profile_date as (
    select
        p.profile_id,
        d.date
    from
        {{ ref('stg_deel_public__profile') }} p
        cross join {{ ref('dim_date') }} d
    where
        d.date <= current_date
        {% if is_incremental() %}
        and d.date >= (select dateadd(d, -7, max(created_at::date)) as v from {{ this }})
        {% else %}
        and d.date >= '2020-01-01'
        {% endif %}
)

-- 3 verify_attempts in last 24h
select
    p.profile_id::int as profile_id,
    1 as rule_id,
    current_timestamp as created_at,
    object_construct('verify_attempts', sum(p.verify_attempts)) as metadata
from payments p
where 
    p.updated_at >= dateadd(d, -1, current_timestamp)
    {% if is_incremental() %}
    and not exists (select 1 as v from {{ this }} i where i.rule_id = 1 and i.profile_id = p.profile_id and i.created_at >= dateadd(d, -1, current_timestamp))
    {% endif %}
group by p.profile_id
having sum(p.verify_attempts) >= 3

-- 10 verify_attempts all time
union all
select
    p.profile_id,
    2 as rule_id,
    max(updated_at) as created_at,
    object_construct('verify_attempts', sum(p.verify_attempts)) as metadata
from payments p
{% if is_incremental() %}
where not exists (select 1 as v from {{ this }} i where i.rule_id = 2 and i.profile_id = p.profile_id)
{% endif %}
group by p.profile_id
having sum(p.verify_attempts) >= 10

-- 5 unique top-ups accounts in 1 month (30 days)
union all
select
    p.profile_id,
    3 as rule_id,
    current_timestamp as created_at,
    object_construct('payment_ids', count(distinct p.payment_id)) as metadata
from top_ups p
where 
    p.updated_at >= dateadd(d, -30, current_timestamp)
    {% if is_incremental() %}
    and not exists (select 1 as v from {{ this }} i where i.rule_id = 3 and i.profile_id = p.profile_id and i.created_at >= dateadd(d, -30, current_timestamp))
    {% endif %}
group by p.profile_id
having count(distinct p.payment_id) >= 5

-- 10 unique topups accounts all time
union all
select
    p.profile_id,
    4 as rule_id,
    max(updated_at) as created_at,
    object_construct('payment_ids', count(distinct p.payment_id)) as metadata
from top_ups p
{% if is_incremental() %}
where not exists (select 1 as v from {{ this }} i where i.rule_id = 4 and i.profile_id = p.profile_id)
{% endif %}
group by p.profile_id
having count(distinct p.payment_id) >= 10

-- Payouts of $25k
union all
select
    t.profile_id,
    5 as rule_id,
    t.created_at,
    object_construct('withdrawal_usd', abs(t.amount_usd)) as metadata
from
    {{ ref('fact_transactions') }} t
    join {{ ref('fact_withdrawals') }} w
        on t.transaction_id = w.transaction_id
where 
    abs(t.amount_usd) >= 25000
    {% if is_incremental() %}
    and t.created_at > (select max(created_at) as v from {{ this }} where rule_id = 5)
    {% endif %}

-- New high and extreme risk country payout
union all
select
    t.profile_id,
    iff(c.rating = 'Extreme', 8, 6) as rule_id,
    p.created_at::timestampntz as created_at,
    object_construct('payout_country', c.alpha_2, 'country_risk', c.rating) as metadata
from
    {{ ref('fact_payments') }} p
    left join {{ ref('fact_transactions') }} t
        on p.transaction_id = t.transaction_id
    left join {{ ref('dim_country') }} c
        on p.country = c.alpha_2
where
    t.profile_id is not null
    and c.rating in ('High', 'Extreme')
    {% if is_incremental() %}
    and p.created_at > (select max(created_at) as v from {{ this }} where rule_id = iff(c.rating = 'Extreme', 8, 6))
    {% endif %}
qualify row_number() over (partition by t.profile_id, p.country, c.rating order by p.created_at desc) = 1

-- New high risk currency payout
union all
select
    t.profile_id,
    iff(c.rating = 'Extreme', 9, 7) as rule_id,
    p.created_at::timestampntz as created_at,
    object_construct('payout_currency', c.currency, 'currency_risk', c.rating) as metadata
from
    {{ ref('fact_payments') }} p
    left join {{ ref('fact_transactions') }} t
        on p.transaction_id = t.transaction_id
    left join {{ ref('dim_country') }} c
        on p.currency = c.currency_code
where
    t.profile_id is not null
    and c.rating in ('High', 'Extreme')
    {% if is_incremental() %}
    and p.created_at > (select max(created_at) as v from {{ this }} where rule_id = iff(c.rating = 'Extreme', 9, 7))
    {% endif %}
qualify row_number() over (partition by t.profile_id, p.currency, c.rating order by p.created_at desc) = 1

-- Any extreme risk country deel card transactions
union all
select
    ifnull(c.profile_id, ce.profile_id) as profile_id,
    10 as rule_id,
    t.created_at::timestampntz as created_at,
    object_construct('payout_country', ct.alpha_2, 'country_risk', ct.rating) as metadata
from
    {{ active_snapshot('card_transactions_snapshot') }} t
    join {{ ref('dim_country') }} ct
        on t.merchant_country = ct.alpha_2
        and ct.rating = 'Extreme'
    join {{ active_snapshot('card_user_snapshot') }} u
        on t.card_user_id = u.card_user_id
    left join {{ ref('dim_profile') }} c
        on t.contractor_id = c.profile_id
        and c.profile_type = 'contractor'
    left join {{ ref('dim_profile') }} ce
        on t.contractor_id is null
        and u.email = ce.email
        and ce.profile_type = 'contractor'
where 
    ifnull(c.profile_id, ce.profile_id) is not null
    {% if is_incremental() %}
    and t.created_at > (select max(created_at) as v from {{ this }} where rule_id = 10)
    {% endif %}

-- Any extreme risk currency deel card transactions
union all
select
    t.contractor_id::int as profile_id,
    11 as rule_id,
    t.created_at::timestampntz as created_at,
    object_construct('payout_currency', t.transaction_currency) as metadata
from {{ active_snapshot('card_transactions_snapshot') }} t
where 
    t.contractor_id is not null
    and exists (select 1 as v from {{ ref('dim_country') }} ct where ct.rating = 'Extreme' and ct.currency_code = t.transaction_currency)
    {% if is_incremental() %}
    and t.created_at > (select max(created_at) as v from {{ this }} where rule_id = 11)
    {% endif %}

-- Client has new contractor from high risk country
union all
select
    c.client_profile_id as profile_id,
    12 as rule_id,
    c.created_at,
    object_construct('country', cn.country, 'contractor_profile_id', c.contractor_profile_id) as metadata
from
    {{ ref('fact_contracts') }} c
    join {{ ref('dim_profile') }} cn
        on c.contractor_profile_id = cn.profile_id
        and cn.profile_type = 'contractor'
    join {{ ref('dim_country') }} ct
        on cn.country = ct.alpha_2
        and ct.rating = 'High'
where 
    c.client_profile_id is not null
    {% if is_incremental() %}
    and c.created_at > (select max(created_at) as v from {{ this }} where rule_id = 12)
    {% endif %}
qualify row_number() over (partition by c.client_profile_id, cn.profile_id order by c.created_at desc) = 1

-- Any extreme risk country profiles
union all
select
    p.profile_id,
    13 as rule_id,
    p.updated_at::timestampntz as created_at,
    object_construct('country', p.country, 'risk', ct.rating) as metadata
from
    {{ ref('stg_deel_public__profile') }} p
    join {{ ref('dim_country') }} ct
        on p.country = ct.alpha_2
        and ct.rating = 'Extreme'
{% if is_incremental() %}
where p.updated_at > (select max(created_at) as v from {{ this }} where rule_id = 13)
{% endif %}

-- Changes to aml related details
union all
select
    profile_id,
    14 as rule_id,
    valid_from::timestampntz as created_at,
    object_construct('updated_at', updated_at) as metadata
from profile_changes
qualify rank() over (partition by profile_id order by valid_from) != 1 -- Do not pick up the original inserted record
{% if is_incremental() %}
except
select
    profile_id,
    rule_id,
    created_at,
    metadata
from {{ this }}
where rule_id = 14
{% endif %}

-- Profile change before high activity, analysis showed few (150) profiles with >= 30 transaciton in 30 days
union all
select
    p.profile_id,
    15 as rule_id,
    current_timestamp as created_at,
    object_construct('transactions_in_30_days', count(*)) as metadata
from
    profile_changes p
    join {{ ref('fact_transactions') }} t
        on p.profile_id = t.profile_id
where
    p.valid_from >= dateadd(d, -30, current_date())
    and t.created_at between p.valid_from and dateadd(d, 30, p.valid_from)
    {% if is_incremental() %}
    and not exists (select 1 as v from {{ this }} i where i.rule_id = 15 and i.profile_id = p.profile_id and created_at >= dateadd(d, -30, current_timestamp))
    {% endif %}
group by p.profile_id
having count(*) >= 30

-- 5 unique withdrawal methods in 1 month (30 days)
union all
select
    p.profile_id::int as profile_id,
    16 as rule_id,
    current_timestamp as created_at,
    object_construct('count_payment_methods', count(*)) as metadata
from {{ active_snapshot('payment_method_snapshot') }} p
where
    p.profile_id is not null
    and p.updated_at >= dateadd(d, -30, current_timestamp)
    {% if is_incremental() %}
    and not exists (select 1 as v from {{ this }} i where i.rule_id = 16 and i.profile_id = p.profile_id and created_at >= dateadd(d, -30, current_timestamp))
    {% endif %}
group by p.profile_id
having count(*) >= 5

-- 10 unique withdrawal methods all time
union all
select
    p.profile_id::int as profile_id,
    17 as rule_id,
    max(created_at)::timestampntz as created_at,
    object_construct('count_payment_methods', count(*)) as metadata
from {{ active_snapshot('payment_method_snapshot') }} p
where 
    p.profile_id is not null
    {% if is_incremental() %}
    and not exists (select 1 as v from {{ this }} i where i.rule_id = 17 and i.profile_id = p.profile_id)
    {% endif %}
group by p.profile_id
having count(*) > 15

-- Anomalous increase in overall transaction amount
union all
select
    i.client_profile_id as profile_id,
    19 as rule_id,
    date_trunc('month', i.created_at) as created_at,
    object_construct(
        'amount_usd_change',
        sum(i.amount_usd) - lag(sum(i.amount_usd)) over (partition by i.client_profile_id order by date_trunc('month', i.created_at))
    ) as metadata
from {{ ref('fact_invoices') }} i
where
    i.is_paid = true
    and i.contract_id > 0
    and i.client_profile_id > 0
    and i.parent_invoice_id is null    
group by 
    i.client_profile_id, 
    date_trunc('month', i.created_at)
qualify sum(i.amount_usd) - lag(sum(i.amount_usd)) over (partition by i.client_profile_id order by date_trunc('month', i.created_at)) >=
        greatest(lag(sum(i.amount_usd)) over (partition by i.client_profile_id order by date_trunc('month', i.created_at)) * 1.5, 250000)
{% if is_incremental() %}
except
select
    profile_id,
    rule_id,
    created_at,
    metadata
from {{ this }}
where rule_id = 19
{% endif %}

-- Anomalous increase in overall transaction volume
union all
select
    i.client_profile_id as profile_id,
    20 as rule_id,
    date_trunc('month', i.created_at) as created_at,
    object_construct(
        'transaction_volume_change',
        count(*) - lag(count(*)) over (partition by i.client_profile_id order by date_trunc('month', i.created_at))
    ) as metadata
from {{ ref('fact_invoices') }} i
where
    i.is_paid = true
    and i.contract_id > 0
    and i.client_profile_id > 0
    and i.parent_invoice_id is not null
    and date_trunc('month', i.created_at) = date_trunc('month', current_date)
group by 
    i.client_profile_id, 
    date_trunc('month', i.created_at)
qualify count(*) - lag(count(*)) over (partition by i.client_profile_id order by date_trunc('month', i.created_at)) >=
        greatest(lag(count(*)) over (partition by i.client_profile_id order by date_trunc('month', i.created_at)) * 1.5, 25)
{% if is_incremental() %}
except
select
    profile_id,
    rule_id,
    created_at,
    metadata
from {{ this }}
where rule_id = 20
{% endif %}

-- High payment, low contractor diversity
union all
select
    i.client_profile_id as profile_id,
    21 as rule_id,
    date_trunc('month', i.created_at) as created_at,
    object_construct('contracts', count(distinct i.contract_id)) as metadata
from 
    {{ ref('fact_invoices') }} i
where 
    date_trunc('month', i.created_at) = date_trunc('month', current_date)
    {% if is_incremental() %}
    and not exists (select 1 as v from {{ this }} t where t.rule_id = 21 and t.profile_id = i.client_profile_id and t.created_at = date_trunc('month', i.created_at))
    {% endif %}
group by 
    i.client_profile_id,
    date_trunc('month', i.created_at)
having 
    sum(i.amount_usd) / count(distinct i.contract_id) >= 30000

-- Client has new contractor from high risk country
union all
select
    c.client_profile_id as profile_id,
    22 as rule_id,
    c.created_at,
    object_construct('country', ct.alpha_2, 'risk', ct.rating, 'contractor_profile_id', c.contractor_profile_id) as metadata
from
    {{ ref('fact_contracts') }} c
    join {{ ref('dim_profile') }} dc
        on c.contractor_profile_id = dc.profile_id
        and dc.profile_type = 'contractor'
    join {{ ref('dim_country') }} ct
        on dc.country = ct.alpha_2
        and ct.rating = 'High'
where
    c.client_profile_id is not null
    {% if is_incremental() %}
    and c.created_at > (select max(created_at) as v from {{ this }} where rule_id = 22)
    {% endif %}
qualify row_number() over (partition by c.client_profile_id, dc.profile_id order by c.created_at desc) = 1

-- Client has contractor payout to a new high risk country
union all
select
    c.client_profile_id as profile_id,
    23 as rule_id,
    p.created_at::timestampntz as created_at,
    object_construct('payout_country', p.country, 'country_risk', ct.rating) as metadata
from
    {{ ref('fact_payments') }} p
    join {{ ref('dim_country') }} ct
        on p.country = ct.alpha_2
        and ct.rating = 'High'
    join {{ ref('fact_transactions') }} t
        on p.transaction_id = t.transaction_id
    join {{ ref('dim_profile') }} dc
        on t.profile_id = dc.profile_id
        and dc.profile_type = 'contractor'
    join {{ ref('fact_contracts') }} c
        on dc.profile_id = c.contractor_profile_id
where
    c.client_profile_id is not null
    {% if is_incremental() %}
    and p.created_at > (select max(created_at) as v from {{ this }} where rule_id = 23)
    {% endif %}
qualify row_number() over (partition by c.client_profile_id, p.country order by p.created_at desc) = 1

-- High number of similar transactions in a short amount of time
union all
select
    d.profile_id,
    24 as rule_id,
    d.date as created_at,
    object_construct('amount_local_currency', t.amount_local_currency, 'currency', t.transaction_currency) as metadata
from
    profile_date d
    left join trasaction_hist t
        on d.date = t.created_date
        and d.profile_id = t.profile_id
qualify sum(t.trans_count) over (partition by t.profile_id, t.amount_local_currency order by d.date rows between 7 preceding and current row) >= 15
{% if is_incremental() %}
except
select
    profile_id,
    rule_id,
    created_at,
    metadata
from {{ this }}
where rule_id = 24
{% endif %}
