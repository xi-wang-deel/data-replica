-- int_netsuite_reconciliation_g2n_payroll

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

with int_netsuite_transaction_lines as (
    select
        transaction_date,
        reconciliation_id,
        transaction_subsidiary_name,
        transaction_subsidiary_full_name,
        account_number,
        usd_amount,
        lc_amount,
        subsidiary_currency_amount
    from {{ ref('int_netsuite_transaction_lines') }}
    where reversal_date is null
),

int_payroll_events as (
    select
        payroll_event_id,
        payroll_event_type
    from {{ ref('int_payroll_events') }}
),

int_g2n_report_items_flattened as (
    select
        g2n_report_id,
        gross_pay,
        other_pay_rates, --use it to calculate gross for India instead of gross_pay
        employer_contribution,
        worker_and_contribution,
        created_at
    from {{ ref('int_g2n_report_items_flattened') }} as f
        inner join int_payroll_events as pe
            on
                f.payroll_event_external_id = pe.payroll_event_id
                and pe.payroll_event_type = 'REGULAR'
),

base_netsuite as (
    select
        transaction_date,
        case
            when ' ' || transaction_subsidiary_name || ' ' ilike '% USA %'
                or ' ' || transaction_subsidiary_name || ' ' ilike '% US %' then 'United states'
            when ' ' || transaction_subsidiary_name || ' ' ilike '% UK %' then 'United Kingdom'
            when transaction_subsidiary_name ilike '%Russia%' then 'Russian Federation'
            when transaction_subsidiary_name ilike '%Nederland%' then 'Netherlands'
            when transaction_subsidiary_name ilike '%Czech%' then 'Czechia'
            when transaction_subsidiary_name ilike '%Macedonia%' then 'North Macedonia'
            else transaction_subsidiary_name
        end as transaction_subsidiary_name,
        transaction_subsidiary_full_name,
        case
            when try_to_number(account_number) in (
                    210200,210204,210205,210213,210214,210216,210218,210219,210223,210224,210225,210228,
                    210230,210434,210439,210501,210503,210504,210505)
                then 'Net Payroll Liability'
            when try_to_number(account_number) in (
                    210202,210203,210208,210209,210210,210211,210212,210217,210226,210229,210423,210502)
                then 'Payroll Contributions liability'
            when try_to_number(account_number) in (
                    601102,601103,601113,601114,601120,601127,601152,601153,601163,601164,601169,601175,
                    611302,611303,611304)
                then 'ER Contributions PL'
            when try_to_number(account_number) in (
                    601000,601100,601101,601104,601105,601106,601107,601108,601109,601110,601111,601115,
                    601116,601117,601118,601121,601123,601125,601126,601150,601151,601154,601155,601156,
                    601157,601158,601159,601160,601161,601165,601166,601167,601168,601170,601172,601174,
                    601177,601204,601308,601176,601190,601191,601192,601205,601309,601201,601200,601202,
                    601203,601301,601302,601303,601304,601305,601306,601307,601600,601601,601602,601500,
                    601502,601501,601511,601112,601162,601700,601701)
                then 'Gross Salary PL'
            else 'Other'
        end as account_category,
        reconciliation_id is not null as has_tms_reconciliation,
        sum(usd_amount) as usd_amount,
        sum(lc_amount) as lc_amount,
        sum(subsidiary_currency_amount) as sc_amount
    from int_netsuite_transaction_lines
    group by all
),

subsidiary_countries as (
    select
        bn.transaction_subsidiary_full_name,
        c.alpha_2,
        c.name
    from base_netsuite as bn
        inner join {{ ref('stg_seeds_countries') }} as c
            on ' ' || regexp_replace(bn.transaction_subsidiary_name, '[^a-zA-Z0-9 ]', '') || ' ' ilike '% ' || coalesce(c.common_name, c.name) || ' %'
    qualify row_number() over (partition by bn.transaction_subsidiary_full_name order by c.alpha_2) = 1
),

netsuite_final as (
    select
        bn.transaction_date,
        bn.transaction_subsidiary_name,
        coalesce(sc.alpha_2, 'Other') as country_code,
        coalesce(sc.name, 'Other') as country_name,
        sum(case when bn.account_category = 'Net Payroll Liability' then sc_amount end) as sc_amount_net_payroll_liability,
        sum(case when bn.account_category = 'Payroll Contributions liability' then sc_amount end) as sc_amount_payroll_contributions_liability,
        sum(case when bn.account_category = 'ER Contributions PL' then sc_amount end) as sc_amount_er_contributions_pl,
        sum(case when bn.account_category = 'Gross Salary PL' then sc_amount end) as sc_amount_gross_salary_pl,
        sum(case when bn.account_category = 'Other' then sc_amount end) as sc_amount_other,
        sum(case when bn.account_category = 'Net Payroll Liability' and bn.has_tms_reconciliation
            then sc_amount end) as to_deduct_balancing_figure_net_payroll,
        sum(case when bn.account_category = 'Payroll Contributions liability' and bn.has_tms_reconciliation
            then sc_amount end) as to_deduct_balancing_figure_payroll_contributions
    from base_netsuite as bn
        left join subsidiary_countries as sc
            on bn.transaction_subsidiary_full_name = sc.transaction_subsidiary_full_name
    group by all
),

g2n_countries as (
    select distinct
        r.g2n_report_id,
        r.client_legal_entity_id,
        r.icp_country_id,
        icp.country,
        c.name
    from {{ ref('stg_deel_public__g2n_report') }} as r
        left join {{ ref('stg_deel_payroll_control_center__icp_countries') }} as icp
            on r.icp_country_id = icp.icp_country_id
        left join {{ ref('stg_seeds_countries') }} as c
            on icp.country = c.alpha_2
),

g2n_final as (
    select
        f.created_at::date as created_date,
        f.g2n_report_id,
        g2n_countries.client_legal_entity_id,
        e.legal_entity_name,
        coalesce(g2n_countries.country, 'Other') as country_code,
        coalesce(g2n_countries.name, 'Other') as country_name,
        sum(case
                when g2n_countries.country = 'IN' then f.other_pay_rates -- code 2102?? there are more
                else f.gross_pay
            end) as gross_pay,
        sum(f.employer_contribution) as er_contribution,
        sum(f.worker_and_contribution) as ee_contribution
    from int_g2n_report_items_flattened as f
        left join g2n_countries
            on f.g2n_report_id = g2n_countries.g2n_report_id
        left join {{ ref('int_legal_entity') }} as e
            on
                g2n_countries.client_legal_entity_id = e.legal_entity_id
    where e.payroll_type = 'EOR'
    group by all
),

ns_g2n_union as (
    select
        transaction_date as report_date,
        transaction_subsidiary_name,
        null as g2n_report_id,
        null as client_legal_entity_id,
        null as legal_entity_name,
        country_code,
        country_name,
        null as gross_pay,
        null as er_contribution,
        null as ee_contribution,
        sc_amount_net_payroll_liability,
        sc_amount_payroll_contributions_liability,
        sc_amount_er_contributions_pl,
        sc_amount_gross_salary_pl,
        sc_amount_other,
        to_deduct_balancing_figure_net_payroll,
        to_deduct_balancing_figure_payroll_contributions,
        'Netsuite' as data_source
    from netsuite_final

    union all

    select
        created_date,
        null,
        g2n_report_id,
        client_legal_entity_id,
        legal_entity_name,
        country_code,
        country_name,
        gross_pay,
        er_contribution,
        ee_contribution,
        null as sc_amount_net_payroll_liability,
        null as sc_amount_payroll_contributions_liability,
        null as sc_amount_er_contributions_pl,
        null as sc_amount_gross_salary_pl,
        null as sc_amount_other,
        null as to_deduct_balancing_figure_net_payroll,
        null as to_deduct_balancing_figure_payroll_contributions,
        'G2N'
    from g2n_final
),

ns_g2n_grouped as (
    select
        date_trunc(month, report_date) as report_month,
        transaction_subsidiary_name,
        g2n_report_id,
        client_legal_entity_id,
        legal_entity_name,
        country_code,
        country_name,
        data_source,
        sum(gross_pay) as gross_pay,
        sum(er_contribution) as er_contribution,
        sum(ee_contribution) as ee_contribution,
        sum(sc_amount_net_payroll_liability) as sc_amount_net_payroll_liability,
        sum(sc_amount_payroll_contributions_liability) as sc_amount_payroll_contributions_liability,
        sum(sc_amount_er_contributions_pl) as sc_amount_er_contributions_pl,
        sum(sc_amount_gross_salary_pl) as sc_amount_gross_salary_pl,
        sum(sc_amount_other) as sc_amount_other,
        sum(to_deduct_balancing_figure_net_payroll) as to_deduct_balancing_figure_net_payroll,
        sum(to_deduct_balancing_figure_payroll_contributions) as to_deduct_balancing_figure_payroll_contributions
    from ns_g2n_union
    group by all
),

transformed as (
    select
        g2n_report_id,
        client_legal_entity_id,
        legal_entity_name,
        transaction_subsidiary_name,
        country_code,
        country_name,
        data_source,
        gross_pay,
        er_contribution,
        ee_contribution,
        sc_amount_net_payroll_liability,
        sc_amount_payroll_contributions_liability,
        sc_amount_er_contributions_pl,
        sc_amount_gross_salary_pl,
        sc_amount_other,
        to_deduct_balancing_figure_net_payroll,
        to_deduct_balancing_figure_payroll_contributions,
        sum(sc_amount_net_payroll_liability) over (partition by transaction_subsidiary_name order by report_month)
            as sc_running_total_net_payroll_liability,
        sum(sc_amount_payroll_contributions_liability) over (partition by transaction_subsidiary_name order by report_month)
            as sc_running_total_payroll_contributions_liability,
        sum(sc_amount_er_contributions_pl) over (partition by transaction_subsidiary_name order by report_month)
            as sc_running_total_er_contributions_pl,
        sum(sc_amount_gross_salary_pl) over (partition by transaction_subsidiary_name order by report_month)
            as sc_running_total_gross_salary_pl,
        report_month
    from ns_g2n_grouped
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['report_month', 'g2n_report_id', 'transaction_subsidiary_name']) }} as unique_key,
        g2n_report_id,
        client_legal_entity_id,
        -- Strings
        legal_entity_name,
        transaction_subsidiary_name,
        country_code,
        country_name,
        data_source,
        -- Numerics
        gross_pay,
        er_contribution,
        ee_contribution,
        sc_amount_net_payroll_liability,
        sc_amount_payroll_contributions_liability,
        sc_amount_er_contributions_pl,
        sc_amount_gross_salary_pl,
        sc_amount_other,
        to_deduct_balancing_figure_net_payroll,
        to_deduct_balancing_figure_payroll_contributions,
        sc_running_total_net_payroll_liability,
        sc_running_total_payroll_contributions_liability,
        lag(sc_running_total_net_payroll_liability) over (partition by transaction_subsidiary_name order by report_month)
            as lag_sc_running_total_net_payroll_liability,
        lag(sc_running_total_payroll_contributions_liability) over (partition by transaction_subsidiary_name order by report_month)
            as lag_sc_running_total_payroll_contributions_liability,
        -- Booleans
        -- Dates
        report_month
        -- Timestamps
        -- Semi-structured data
    from transformed
)

select *
from final
