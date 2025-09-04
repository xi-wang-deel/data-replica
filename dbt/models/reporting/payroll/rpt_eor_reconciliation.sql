-- rpt_eor_reconciliation.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
) }}

/* creating a list of fields to use in WHERE statement in two different CTEs */
-- set list for fields without pattern
-- "mobility_" and "_fee" will be excluded directly in where condition
{% set hourly_report_types = ['deposit','eor_funding_statement', 'external_legal_advisory_cost','prepaid_billing'] %}

/* creating a list of EOR entity ID to be added in report */
/*
    entity list:
    https://docs.google.com/spreadsheets/d/1hmPeJqUFjARXsPVykyge_uUUCnfVqnylyUW-0I4oVcc/edit?gid=0#gid=0
*/
{% set validated_eor_entity_id = [
    '27670', '27644', '27689', '27673', '27672', '27639', '27638',
    '43769', '27692', '45436', '27661', '27654', '27669', '56607',
    '34824', '27700', '30949', '31796', '27667', '27677', '27688',
    '28583', '27708', '60130', '27666', '27940', '30758', '27683',
    '27687'
    ] %} -- Todo: add a mapping of EOR ID and Country

with date_spine as (
    select distinct first_day_of_month from {{ ref('dim_date') }}
),

dim_contracts as (
    select
        contract_id,
        contract_oid,
        client_legal_entity_id
    from {{ ref('dim_contracts') }}
),

off_cycles as (
    select
        invoice_id,
        contract_id,
        due::date as due_date,
        created_at::date as created_at_date,
        payroll_event_external_id
    from {{ ref('fact_eor_off_cycles') }}
),

hourly_report as (
    select
        invoice_id,
        type,
        sum(total) as total
    from {{ ref('fact_hourly_report') }}
    where
        deleted_at is null
        /* getting only the invoice components from payroll cycle to match with payroll document (g2n) */
        and type not in ('{{ hourly_report_types | join("', '") }}')
        and type not like 'mobility_%'
        and type not like '%_fee'
    group by all
),

deduction_hourly_report as (
    select
        invoice_id,
        sum(total) as total
    from {{ ref('fact_hourly_report') }}
    where
        deleted_at is null
        /* identifying the fees and non-payroll components in invoice to deduct from the invoice amount,
            allowing to compare the invoice payroll components with payroll components in G2N
        */
        and (
            type in ('{{ hourly_report_types | join("', '") }}')
            or type like 'mobility_%'
            or type like '%_fee'
        )
    group by all
),

invoices as (
    select *
    from {{ ref('dim_child_invoices') }}
),

fact_invoices as (
    select * from invoices
    where
        status not in ('failed', 'skipped', 'cancelled', 'credited')
        and issued_at >= '2023-06-01'
        and type not in ('EOR_DEPOSIT', 'CREDIT_NOTE') -- EOR DEPOSIT and CREDIT NOTE invoices are not related with payroll components
),

invoice_components as (
    select
        /* getting the invoice components amount per invoice */
        i.invoice_id,
        hr.total as invoice_component_amount,
        hr.type as invoice_component_type
    from fact_invoices as i
        left join hourly_report as hr
            on i.invoice_id = hr.invoice_id --to get the invoice components
    union all
    select
        /* creating one row for the invoice total amount to compare with G2N total amount */
        i.invoice_id,
        i.amount - coalesce(dhr.total, 0) as invoice_component_amount,
        'total' as invoice_component_type
    from fact_invoices as i
        left join deduction_hourly_report as dhr
            on i.invoice_id = dhr.invoice_id -- to deduct fees and non payrolls components from invoice amount
),

invoice_components_joined as (
    select
        /* getting invoice level dimension and off cycle payroll fields to join later with G2N ctes */
        ic.invoice_id,
        fact_invoices.invoice_oid,
        fact_invoices.contract_id,
        contracts.contract_oid,
        fact_invoices.currency as invoice_currency,
        fact_invoices.conversion_rate as invoice_currency_fx_rate,
        ic.invoice_component_type,
        ic.invoice_component_amount,
        fact_invoices.is_paid as is_invoice_paid,
        fact_invoices.paid_at as invoice_paid_at,
        fact_invoices.issued_at as invoice_issued_at,
        off.invoice_id is not null as is_offycle,
        off.payroll_event_external_id as off_cycle_payroll_event_external_id,
        coalesce(pc.start_at::date, off.created_at_date) as payment_cycle_start_date,
        pc.end_at::date as payment_cycle_end_date

    from invoice_components as ic
        inner join fact_invoices
            on ic.invoice_id = fact_invoices.invoice_id
        left join {{ ref('fact_invoices_payment_cycles') }} as ipc -- to get payment cycle iD
            on ic.invoice_id = ipc.invoice_id
        left join {{ ref('fact_payment_cycle') }} as pc -- to get cycle START and END dates
            on ipc.payment_cycle_id = pc.payment_cycle_id
        left join off_cycles as off
            on ic.invoice_id = off.invoice_id
        left join dim_contracts as contracts
            on fact_invoices.contract_id = contracts.contract_id
),

/* splitting invoice cte to join G2N CTEs with different join logic */
invoice_regular_cycle as (
    select * from invoice_components_joined where is_offycle = false
),

invoice_off_cycle as (
    select * from invoice_components_joined where is_offycle = true
),

/* Some cycles, specially OFF CYCLES can create more than one G2N report item ID per contract per cycle
   The idea to have an  array agg for the field is to keep the data at G2N report level for each contract
    and therefore match the cycle amount from G2N document with invoice amount without duplicating records.
    REGULAR cycles could generate G2N in monthly or biweekly frequency. The next two CTEs is to prepare the G2N data for both frequencies
*/

adjustments as (
    select
        ua.adjustments_id,
        pea.payroll_event_id,
        ua.contract_oid,
        contracts.contract_id,
        lower(ua.adjustment_type) as adjustment_type,
        ua.contract_currency_amount as adjustment_amount,
        odp.invoice_id,
        pc.cycle_start_date,
        last_day(pc.cycle_end_date, month) as cycle_end_date
    from {{ ref('unified_adjustments') }} as ua
        -- to get the payroll event id of adjustment
        inner join {{ ref('stg_deel_adjustments__payroll_event_adjustments') }} as pea
            on ua.adjustments_id = pea.adjustment_id
        -- to get invoice ID for off cycle adjustments (ODP)
        left join {{ ref('stg_deel_adjustments__on_demand_payroll') }} as odp
            on ua.on_demand_payroll_id = odp.on_demand_payroll_id
        left join {{ ref('fact_payroll_cycles') }} as pc
            on pea.payroll_event_id = pc.payroll_event_id
        left join dim_contracts as contracts
            on ua.contract_oid = contracts.contract_oid
    -- only adjustments REIMBURSED to worker/contract
    where ua.adjustment_status = 'REIMBURSED'
),

off_cycle_adjustments as (
    select * from adjustments where invoice_id is not null
),

regular_cycle_adjustments as (
    select * from adjustments where invoice_id is null
),

agg_adjustments_type_level_regular_cycles as (
    -- aggregated data because the same cycle, one contract could have 2+ adjustments
    -- data to be compare G2N numbers at invoice component level
    select
        contract_oid,
        contract_id,
        adjustment_type,
        cycle_end_date,
        invoice_id,
        sum(adjustment_amount) as adjustment_amount
    from regular_cycle_adjustments
    group by all
),

agg_adjustments_cycle_level_regular_cycles as (
    -- aggregated data because the same cycle, one contract could have 2+ adjustments
    -- data to be compare total G2N with total invoice amount
    select
        contract_oid,
        contract_id,
        cycle_end_date,
        invoice_id,
        sum(adjustment_amount) as total_adjustment_amount
    from regular_cycle_adjustments
    group by all
),

agg_adjustments_type_level_off_cycles as (
    -- aggregated data because the same cycle, one contract could have 2+ adjustments
    -- data to be compare G2N numbers at invoice component level
    select
        contract_oid,
        contract_id,
        adjustment_type,
        invoice_id,
        listagg(payroll_event_id, ' | ') within group (order by cycle_start_date asc) as payroll_event_external_id,
        sum(adjustment_amount) as adjustment_amount
    from off_cycle_adjustments
    group by all
),

agg_adjustments_cycle_level_off_cycles as (
    -- aggregated data because the same cycle, one contract could have 2+ adjustments
    -- data to be compare total G2N with total invoice amount
    select
        contract_oid,
        contract_id,
        invoice_id,
        listagg(payroll_event_id, ' | ') within group (order by cycle_start_date asc) as payroll_event_external_id,
        sum(adjustment_amount) as total_adjustment_amount
    from off_cycle_adjustments
    group by all
),

g2n_currency as (
    select
        g2n_report_id,
        g2n_currency_code
    from {{ ref('int_g2n_reports') }}
    where g2n_deleted_at is null
),

g2n as (
    select
        ri.*,
        r.payroll_event_external_id,
        r.g2n_created_at,
        pc.payroll_legal_entity_id,
        pc.payroll_legal_entity_country_code,
        pc.payroll_event_type,
        pc.cycle_start_date,
        pc.cycle_end_date,
        pc.fx_conversion_date as cycle_fx_conversion_date,
        pc.fx_rate as cycle_fx_rate,
        pc.fx_destination_currency as cycle_fx_destination_currency,
        pc.fx_source_currency as cycle_fx_source_currency,

        --coalesce for cases where don't have information about the contract currency
        --it is a good assumption to consider the currency as the local currency since any change in contract currency will be, from the first time, from local currency to another currency (usually USD)
        coalesce(et.compensation_currency, currency.g2n_currency_code) as contract_currency,
        coalesce(contract_currency != pc.fx_destination_currency, false) as has_contract_fx_conversion --coalesce since some cycles don't have conversion
    from {{ ref('gross_to_net_payroll_report_items') }} as ri
        inner join {{ ref('gross_to_net_payroll_reports') }} as r
            on ri.g2n_report_id = r.g2n_report_id
        inner join {{ ref('fact_payroll_cycles') }} as pc
            on r.payroll_event_external_id = pc.payroll_event_id
        left join g2n_currency as currency
            on ri.g2n_report_id = currency.g2n_report_id
        left join {{ ref('int_employment_terms_scd') }} as et
            on
                ri.contract_id = et.contract_id
                and pc.cycle_lock_at::date between et.effective_from::date and coalesce(et.effective_to::date, '2999-01-01')
    where ri.contract_id is not null
),
/*
    Code below in next CTEs are to get the G2N amounts converted by FX when the contract has the converions
    It impacts contracts that are get paid in a currency different from G2N currency
 */
{% set column_names = dbt_utils.get_filtered_columns_in_relation(
    from=ref('gross_to_net_payroll_report_items'),
    except=["g2n_report_item_id", "g2n_report_id", "contract_id", "contract_oid", "employee_name", "created_at", "updated_at"]
) %}

g2n_with_converted_amounts as (
    select
        g2n.* exclude (cycle_fx_conversion_date, cycle_fx_rate, cycle_fx_destination_currency, cycle_fx_source_currency, has_contract_fx_conversion),
        iff(g2n.has_contract_fx_conversion = false, null, g2n.cycle_fx_rate) as contract_fx_rate,
        iff(g2n.has_contract_fx_conversion = false, null, g2n.cycle_fx_conversion_date) as contract_fx_conversion_date,
        iff(g2n.has_contract_fx_conversion = false, null, g2n.cycle_fx_destination_currency) as contract_fx_destination_currency,
        iff(g2n.has_contract_fx_conversion = false, null, g2n.cycle_fx_source_currency) as contract_fx_source_currency{% if column_names %},
        {% endif %}

    {% for column_name in column_names %}--noqa
            to_number(
                round(g2n.{{ column_name|lower }} / coalesce(iff(g2n.has_contract_fx_conversion = false, null, g2n.cycle_fx_rate), 1), 2), 18, 2
            )
                as {{ column_name|lower }}_contract_currency{% if not loop.last %},
            {% endif %}

    {% endfor %}--noqa

    from g2n
),

prep_g2n_regular_cycles as (
    select
        * exclude (cycle_start_date, cycle_end_date),
        /*
            invoice connects with payment database that is MONTHLY regardless of the G2N generation being MONTHLY or BIWEEKLY.
            Therefore I am adjusting the cycle start date of both cycles to be YYYY-MM-01 and cycle end date to be YYYY-MM-LAST_DAY
             what makes it possible to join downstream with payment and invoice data.
        */
        date_trunc(month, cycle_start_date) as cycle_start_date,
        last_day(cycle_end_date, month) as cycle_end_date
    from g2n_with_converted_amounts
    where payroll_event_type = 'REGULAR'
),

/*
    CTE to aggregate G2N data to have one line per contract per month. The CTE above prepared BIWEEKLY cycles
    in which the same contract has two cycles in the same month.
*/
g2n_regular_cycles as (
    select
        payroll_legal_entity_id,
        payroll_legal_entity_country_code,
        payroll_event_type,
        cycle_start_date,
        cycle_end_date,
        contract_id,
        contract_oid,
        listagg(g2n_report_id, ' | ') within group (order by g2n_report_id asc)::string as g2n_report_id,
        listagg(payroll_event_external_id, ' | ') within group (order by g2n_report_id asc) as payroll_event_external_id,
        array_agg(contract_fx_conversion_date::string) within group (order by created_at asc, g2n_report_item_id asc) as contract_fx_conversion_date, --need to by array to show empty values as []
        array_agg(contract_fx_rate::string) within group (order by created_at asc, g2n_report_item_id asc) as contract_fx_rate, --need to by array to show empty values as []
        array_agg(contract_fx_destination_currency) within group (order by created_at asc, g2n_report_item_id asc) as contract_fx_destination_currency, --need to by array to show empty values as []
        array_agg(contract_fx_source_currency) within group (order by created_at asc, g2n_report_item_id asc) as contract_fx_source_currency, --need to by array to show empty values as []
        array_agg(g2n_report_item_id) within group (order by created_at asc, g2n_report_item_id asc) as g2n_report_item_id{% if column_names %},{% endif %} --need to by array to show empty values as []

    {% for column_name in column_names %}--noqa
            round(sum({{ column_name|lower }}), 2) as {{ column_name|lower }},
            round(sum({{ column_name|lower }}_contract_currency), 2) as {{ column_name|lower }}_contract_currency{% if not loop.last %},{% endif %}
    {% endfor %}--noqa

    from prep_g2n_regular_cycles
    group by all
),

/* Some cycles, specially OFF CYCLES can create more than one G2N report item ID per contract per cycle
   The idea to have an  array agg for the field is to keep the data at G2N report level for each contract
    and therefore match the cycle amount from G2N document with invoice amount without duplicating records
*/
g2n_off_cycles as (
    select
        payroll_legal_entity_id,
        payroll_legal_entity_country_code,
        payroll_event_type,
        cycle_start_date,
        cycle_end_date,
        contract_id,
        contract_oid,
        g2n_report_id::string as g2n_report_id,
        payroll_event_external_id,
        array_agg(contract_fx_conversion_date::string) within group (order by created_at asc, g2n_report_item_id asc) as contract_fx_conversion_date, --need to by array union all with REGULAR cte above
        array_agg(contract_fx_rate::string) within group (order by created_at asc, g2n_report_item_id asc) as contract_fx_rate, --need to by array union all with REGULAR cte above
        array_agg(contract_fx_destination_currency) within group (order by created_at asc, g2n_report_item_id asc) as contract_fx_destination_currency, --need to by array union all with REGULAR cte above
        array_agg(contract_fx_source_currency) within group (order by created_at asc, g2n_report_item_id asc) as contract_fx_source_currency, --need to by array union all with REGULAR cte above
        array_agg(g2n_report_item_id) within group (order by created_at asc) as g2n_report_item_id{% if column_names %},{% endif %} --need to by array union all with REGULAR cte above

    {% for column_name in column_names %}--noqa
            round(sum({{ column_name|lower }}), 2) as {{ column_name|lower }},
            round(sum({{ column_name|lower }}_contract_currency), 2) as {{ column_name|lower }}_contract_currency{% if not loop.last %},{% endif %}
    {% endfor %}--noqa

    from g2n_with_converted_amounts
    where payroll_event_type = 'OFFCYCLE'
    group by all
),

/* joining G2N and invoice for REGULAR cycles */
invoice_joined_regular_g2n as (
    select
        i.*,
        g2nrc.* exclude (contract_id),
        coalesce(adj_type.adjustment_amount, 0) as adjustment_amount,
        coalesce(adj_cycle.total_adjustment_amount, 0) as total_adjustment_amount
    from invoice_regular_cycle as i
        left join g2n_regular_cycles as g2nrc
            on
                i.contract_id = g2nrc.contract_id
                and i.payment_cycle_end_date = g2nrc.cycle_end_date
        left join agg_adjustments_type_level_regular_cycles as adj_type
            on
                i.contract_id = adj_type.contract_id
                and i.payment_cycle_end_date = adj_type.cycle_end_date
                and i.invoice_component_type = adj_type.adjustment_type
        left join agg_adjustments_cycle_level_regular_cycles as adj_cycle
            on
                i.contract_id = adj_cycle.contract_id
                and i.payment_cycle_end_date = adj_cycle.cycle_end_date
                and i.invoice_component_type = 'total'
),

/* joining G2N and invoice for OFF CYCLES */
invoice_g2n_off_cycles as (
    select
        i.*,
        g2noc.* exclude (contract_id),
        coalesce(adj_type.adjustment_amount, 0) as adjustment_amount,
        coalesce(adj_cycle.total_adjustment_amount, 0) as total_adjustment_amount
    from invoice_off_cycle as i
        left join g2n_off_cycles as g2noc
            on
                i.contract_id = g2noc.contract_id
                and i.off_cycle_payroll_event_external_id = g2noc.payroll_event_external_id
        left join agg_adjustments_type_level_off_cycles as adj_type
            on
                i.contract_id = adj_type.contract_id
                and i.invoice_id = adj_type.invoice_id
                and i.invoice_component_type = adj_type.adjustment_type
        left join agg_adjustments_cycle_level_off_cycles as adj_cycle
            on
                i.contract_id = adj_cycle.contract_id
                and i.invoice_id = adj_cycle.invoice_id
                and i.invoice_component_type = 'total'
),

/* joining all data, regular and off cycle, in one cte */
all_invoices_joined_g2n as (
    select * from invoice_joined_regular_g2n
    union all
    select * from invoice_g2n_off_cycles
),

/* creating reconciliation fields, comparing invoice with g2n */
reconciliation_in_g2n_currency as ( -- TODO: separate offcycle from regular cycle logic
    select
            --- General fields
        {{ dbt_utils.generate_surrogate_key(['  date_spine.first_day_of_month',
                                                'ig2n.contract_id',
                                                'ig2n.invoice_id',
                                                'ig2n.g2n_report_item_id',
                                                'ig2n.invoice_component_type']) }}
            as unique_key,
        date_spine.first_day_of_month,

        --- Contract fields
        ig2n.contract_id,
        c.contract_oid,

        --- Payroll fields
        eorc.contract_owning_legal_entity_id as payroll_legal_entity_id,
        le.legal_entity_name,
        coalesce(ig2n.payroll_legal_entity_country_code, le.country_code) as payroll_legal_entity_country_code,
        ig2n.g2n_report_id,
        ig2n.g2n_report_item_id,
        ig2n.payroll_event_external_id,
        ig2n.payroll_event_type,
        ig2n.cycle_start_date,
        ig2n.cycle_end_date,
        eorc.contract_owning_legal_entity_id in ('{{ validated_eor_entity_id | join("', '") }}') as is_entity_validated, --noqa
        ig2n.contract_fx_rate,
        ig2n.contract_fx_conversion_date,
        ig2n.contract_fx_destination_currency,
        ig2n.contract_fx_source_currency,

        --- Invoice fields
        ig2n.invoice_id,
        ig2n.invoice_oid,
        ig2n.invoice_currency,
        ig2n.invoice_currency_fx_rate,
        ig2n.is_invoice_paid,
        ig2n.invoice_paid_at,
        ig2n.invoice_issued_at,

        --- Reconciliation fields
        ig2n.invoice_component_type,
        ig2n.invoice_component_amount,

        /* Case when logic to get the g2n amount in LOCAL CURRENCY */
        case
            when ig2n.invoice_component_type = 'total'
                then
                    coalesce(ig2n.base_salary, ig2n.g2n_subcategory_pay_rate) --WORK component type
                    + ig2n.g2n_subcategory_pay_rate --WORK component type
                    + ig2n.other_pay_rates -- --WORK component type
                    + ig2n.total_adjustment_amount --ALLOWANCE, EXPENSES, BONUSES, SALARY ADVANCE component type
                    + ig2n.allowance_non_taxable --ALLOWANCE, EXPENSES, BONUSES, SALARY ADVANCE component type
                    + ig2n.allowance___other --ALLOWANCE, EXPENSES, BONUSES, SALARY ADVANCE component type
                    + ig2n.backdated_salary --ALLOWANCE, EXPENSES, BONUSES, SALARY ADVANCE component type
                    + ig2n.bonus_payment --ALLOWANCE, EXPENSES, BONUSES, SALARY ADVANCE component type
                    + ig2n.bonus___other --ALLOWANCE, EXPENSES, BONUSES, SALARY ADVANCE component type
                    + ig2n.bonus --ALLOWANCE, EXPENSES, BONUSES, SALARY ADVANCE component type
                    + ig2n.expense_reimbursement_not_taxable --ALLOWANCE, EXPENSES, BONUSES, SALARY ADVANCE component type
                    + ig2n.expenses_net --ALLOWANCE, EXPENSES, BONUSES, SALARY ADVANCE component type
                    + ig2n.other_wage_additions --ALLOWANCE, EXPENSES, BONUSES, SALARY ADVANCE component type
                    + ig2n.eor_ops_employer_contributions --EMPLOYER CONTRIBUTION component type
                    + ig2n.eor_ops_vacation_accrual_payout --ACCRUED HOLIDAY component type
                    + ig2n.severance --SEVERANCE component type
                    - ig2n.g2n_gross_deductions

            when ig2n.invoice_component_type = 'allowance'
                then
                    case
                        when ig2n.payroll_legal_entity_id = '27643' --Deel Poland
                            then
                                ig2n.allowance
                        else
                            ig2n.allowance_non_taxable
                            + ig2n.other_wage_additions
                            + ig2n.allowance___other
                    end
            when ig2n.invoice_component_type = 'salary_advance' then ig2n.adjustment_amount
            when
                ig2n.invoice_component_type = 'employer_cost'
                then
                    /*
                        Indirect calculation of employer contribution for EOR Spain in Au-24
                        For some reason this month is the only one with value 0 in field employer contribution which is wrong
                    */
                    case
                        when ig2n.eor_ops_employer_contributions = 0
                            then
                                (
                                    ig2n.wage_additions___country_specific
                                    + ig2n.other_taxes_er
                                    + ig2n.er___social_security
                                    + ig2n.health_and_safety_training
                                )
                        else
                            (
                                ig2n.wage_additions___country_specific
                                + ig2n.eor_ops_employer_contributions
                                + ig2n.health_and_safety_training
                            )
                    end
            when ig2n.invoice_component_type = 'expense'
                then
                    ig2n.expense_reimbursement_not_taxable
                    + ig2n.expenses_net
            when (ig2n.invoice_component_type = 'work' or ig2n.invoice_component_type = 'g2n_subcategory_pay_rate')
                then
                    coalesce(ig2n.base_salary, ig2n.g2n_subcategory_pay_rate)
                    + coalesce(ig2n.g2n_subcategory_pay_rate, 0)
                    + coalesce(ig2n.other_pay_rates, 0)
            when ig2n.invoice_component_type = 'bonus'
                then
                    ig2n.bonus_payment
                    + ig2n.bonus___other
                    + ig2n.bonus
            when ig2n.invoice_component_type = 'health_allowance'
                then
                    case
                        when ig2n.payroll_legal_entity_id = '27673' then ig2n.allianz_health_ins
                        else 0
                    end
            when ig2n.invoice_component_type = 'accrued_holiday' then ig2n.eor_ops_vacation_accrual_payout
            when ig2n.invoice_component_type = 'severance' then ig2n.eor_ops_severance_payout
            when ig2n.invoice_component_type = '13th_14th_month_salary' then ig2n._13th_14th_month
            when ig2n.invoice_component_type = 'life_insurance'
                then
                    case
                        when ig2n.payroll_legal_entity_id = '27673' then ig2n.allianz_life_ins
                        else ig2n.life_insurance_benefit + ig2n.life_insurance
                    end
            -- to address records for EOR South Africa (27689)
            when ig2n.invoice_component_type = 'other' then ig2n.notice_pay
            when ig2n.invoice_component_type = 'pension'
                then
                    case
                        when ig2n.payroll_legal_entity_id = '27672' then ig2n.er_rrsp --mapped for Canada
                        else 0 -- to be mapped other countries
                    end
            when ig2n.invoice_component_type = 'signing_bonus'
                then
                    case
                        /* few records with invoice signing_bonus and G2N considering bonus country specific as bonus value */
                        when ig2n.payroll_legal_entity_id = '27670' then ig2n.sign_on_bonus + ig2n.bonus___country_specific
                        /* few records have signing_bonus in invoice with G2N bonus_payment matching the value */
                        when ig2n.payroll_legal_entity_id in ('27689', '27673') then ig2n.bonus_payment
                        else ig2n.sign_on_bonus
                    end
            when ig2n.invoice_component_type = 'g2n_net_pay' then ig2n.net_pay
            when ig2n.invoice_component_type = 'g2n_employer_contributions' then ig2n.employer_contribution
            when ig2n.invoice_component_type = 'g2n_worker_tax_and_contributions' then ig2n.worker_and_contribution
            when ig2n.invoice_component_type = 'g2n_eor_net_pay_without_expenses' then ig2n.net_pay_without_expenses
            when ig2n.invoice_component_type = 'g2n_subcategory_severance'
                then ig2n.severance
            when ig2n.invoice_component_type = 'g2n_total_expenses'
                then coalesce(ig2n.expenses_net, ig2n.expense_reimbursement_not_taxable)
            when ig2n.invoice_component_type = 'g2n_other_adjustments' then ig2n.other_adjustments
            when ig2n.invoice_component_type = 'g2n_subcategory_vacation_payout'
                then
                    case
                        when ig2n.payroll_legal_entity_id = '27704'
                            then ig2n.vacation_payout
                        else iff(ig2n.vacation_pay_current_month = 0, ig2n.eor_ops_vacation_accrual_payout, ig2n.vacation_pay_current_month)
                    end
            when ig2n.invoice_component_type = 'g2n_odp_offset' then ig2n.odp_offset
            when ig2n.invoice_component_type = 'g2n_subcategory_wage_additions'
                then
                    case
                        when ig2n.payroll_legal_entity_id = '27704'
                            then
                                ig2n._13th_14th_month
                                + ig2n.other_wage_additions
                                + ig2n.backdated_salary
                        else
                            ig2n.vacation_payout
                            + ig2n._13th_14th_month
                            + ig2n.other_wage_additions
                            + ig2n.backdated_salary
                    end
            when ig2n.invoice_component_type = 'g2n_gross_deductions' then ig2n.g2n_gross_deductions
            else 0

        end as g2n_amount,

        /* END OF LOCAL CURRENCY LOGIC */

        -- case when logic for g2n value in a currency other than the local currency when there is an fx conversion
        -- only G2N values should be converted; allowance is calculated in the invoice currency already
        case
            when ig2n.invoice_component_type = 'total'
                then
                    coalesce(ig2n.base_salary_contract_currency, ig2n.g2n_subcategory_pay_rate_contract_currency) --WORK component type
                    + ig2n.g2n_subcategory_pay_rate_contract_currency --WORK component type
                    + ig2n.other_pay_rates_contract_currency -- --WORK component type
                    + ig2n.total_adjustment_amount --ALLOWANCE, EXPENSES, BONUSES, SALARY ADVANCE component type
                    + ig2n.allowance_non_taxable_contract_currency --ALLOWANCE, EXPENSES, BONUSES, SALARY ADVANCE component type
                    + ig2n.allowance___other_contract_currency --ALLOWANCE, EXPENSES, BONUSES, SALARY ADVANCE component type
                    + ig2n.backdated_salary_contract_currency --ALLOWANCE, EXPENSES, BONUSES, SALARY ADVANCE component type
                    + ig2n.bonus_payment_contract_currency --ALLOWANCE, EXPENSES, BONUSES, SALARY ADVANCE component type
                    + ig2n.bonus___other_contract_currency --ALLOWANCE, EXPENSES, BONUSES, SALARY ADVANCE component type
                    + ig2n.bonus_contract_currency --ALLOWANCE, EXPENSES, BONUSES, SALARY ADVANCE component type
                    + ig2n.expense_reimbursement_not_taxable_contract_currency --ALLOWANCE, EXPENSES, BONUSES, SALARY ADVANCE component type
                    + ig2n.expenses_net_contract_currency --ALLOWANCE, EXPENSES, BONUSES, SALARY ADVANCE component type
                    + ig2n.other_wage_additions_contract_currency --ALLOWANCE, EXPENSES, BONUSES, SALARY ADVANCE component type
                    + ig2n.eor_ops_employer_contributions_contract_currency --EMPLOYER CONTRIBUTION component type
                    + ig2n.eor_ops_vacation_accrual_payout_contract_currency --ACCRUED HOLIDAY component type
                    + ig2n.severance_contract_currency --SEVERANCE component type
                    - ig2n.g2n_gross_deductions_contract_currency

            when ig2n.invoice_component_type = 'allowance'
                then
                    case
                        when ig2n.payroll_legal_entity_id = '27643' --Deel Poland
                            then
                                ig2n.allowance_contract_currency
                        else
                            ig2n.allowance_non_taxable_contract_currency
                            + ig2n.other_wage_additions_contract_currency
                            + ig2n.allowance___other_contract_currency
                    end
            when ig2n.invoice_component_type = 'salary_advance' then ig2n.adjustment_amount
            when
                ig2n.invoice_component_type = 'employer_cost'
                then
                    /*
                        Indirect calculation of employer contribution for EOR Spain in Au-24
                        For some reason this month is the only one with value 0 in field employer contribution which is wrong
                    */
                    case
                        when ig2n.eor_ops_employer_contributions = 0
                            then
                                (
                                    ig2n.wage_additions___country_specific_contract_currency
                                    + ig2n.other_taxes_er_contract_currency
                                    + ig2n.er___social_security_contract_currency
                                    + ig2n.health_and_safety_training_contract_currency
                                )
                        else
                            (
                                ig2n.wage_additions___country_specific_contract_currency
                                + ig2n.eor_ops_employer_contributions_contract_currency
                                + ig2n.health_and_safety_training_contract_currency
                            )
                    end
            when ig2n.invoice_component_type = 'expense'
                then
                    ig2n.expense_reimbursement_not_taxable_contract_currency
                    + ig2n.expenses_net_contract_currency
            when (ig2n.invoice_component_type = 'work' or ig2n.invoice_component_type = 'g2n_subcategory_pay_rate')
                then
                    coalesce(ig2n.base_salary_contract_currency, ig2n.g2n_subcategory_pay_rate_contract_currency)
                    + coalesce(ig2n.g2n_subcategory_pay_rate_contract_currency, 0)
                    + coalesce(ig2n.other_pay_rates_contract_currency, 0)
            when ig2n.invoice_component_type = 'bonus'
                then
                    ig2n.bonus_payment_contract_currency
                    + ig2n.bonus___other_contract_currency
                    + ig2n.bonus_contract_currency
            when ig2n.invoice_component_type = 'health_allowance'
                then
                    case
                        when ig2n.payroll_legal_entity_id = '27673' then ig2n.allianz_health_ins_contract_currency
                        else
                            ig2n.private_medical_insurance_contract_currency
                            + ig2n.health__wellness_allowance_contract_currency
                            + ig2n.healthcare_benefit_in_kind_contract_currency
                    end
            when ig2n.invoice_component_type = 'accrued_holiday' then ig2n.eor_ops_vacation_accrual_payout_contract_currency
            when ig2n.invoice_component_type = 'severance' then ig2n.eor_ops_severance_payout_contract_currency
            when ig2n.invoice_component_type = '13th_14th_month_salary' then ig2n._13th_14th_month_contract_currency
            when ig2n.invoice_component_type = 'life_insurance'
                then
                    case
                        when ig2n.payroll_legal_entity_id = '27673' then ig2n.allianz_life_ins_contract_currency
                        else ig2n.life_insurance_benefit_contract_currency + ig2n.life_insurance_contract_currency
                    end
            -- to address records for EOR South Africa (27689)
            when ig2n.invoice_component_type = 'other' then ig2n.notice_pay_contract_currency
            when ig2n.invoice_component_type = 'pension'
                then
                    case
                        when ig2n.payroll_legal_entity_id = '27672' then ig2n.er_rrsp_contract_currency --mapped for Canada
                        else 0 -- to be mapped other countries
                    end
            when ig2n.invoice_component_type = 'signing_bonus'
                then
                    case
                        /* few records with invoice signing_bonus and G2N considering bonus country specific as bonus value */
                        when ig2n.payroll_legal_entity_id = '27670'
                            then ig2n.sign_on_bonus_contract_currency + ig2n.bonus___country_specific_contract_currency
                        /* few records have signing_bonus in invoice with G2N bonus_payment matching the value */
                        when ig2n.payroll_legal_entity_id in ('27689', '27673') then ig2n.bonus_payment_contract_currency
                        else ig2n.sign_on_bonus_contract_currency
                    end
            when ig2n.invoice_component_type = 'g2n_net_pay' then ig2n.net_pay_contract_currency
            when ig2n.invoice_component_type = 'g2n_employer_contributions' then ig2n.employer_contribution_contract_currency
            when ig2n.invoice_component_type = 'g2n_worker_tax_and_contributions' then ig2n.worker_and_contribution_contract_currency
            when ig2n.invoice_component_type = 'g2n_eor_net_pay_without_expenses' then ig2n.net_pay_without_expenses_contract_currency
            when ig2n.invoice_component_type = 'g2n_subcategory_severance'
                then ig2n.severance_contract_currency
            when ig2n.invoice_component_type = 'g2n_total_expenses'
                then coalesce(ig2n.expenses_net_contract_currency, ig2n.expense_reimbursement_not_taxable_contract_currency)
            when ig2n.invoice_component_type = 'g2n_other_adjustments' then ig2n.other_adjustments_contract_currency
            when ig2n.invoice_component_type = 'g2n_subcategory_vacation_payout'
                then
                    case
                        when ig2n.payroll_legal_entity_id = '27704'
                            then ig2n.vacation_payout_contract_currency
                        else
                            iff(
                                ig2n.vacation_pay_current_month_contract_currency = 0,
                                ig2n.eor_ops_vacation_accrual_payout_contract_currency,
                                ig2n.vacation_pay_current_month_contract_currency
                            )
                    end
            when ig2n.invoice_component_type = 'g2n_odp_offset' then ig2n.odp_offset_contract_currency
            when ig2n.invoice_component_type = 'g2n_subcategory_wage_additions'
                then
                    case
                        when ig2n.payroll_legal_entity_id = '27704'
                            then
                                ig2n._13th_14th_month_contract_currency
                                + ig2n.other_wage_additions_contract_currency
                                + ig2n.backdated_salary_contract_currency
                        else
                            ig2n.vacation_payout_contract_currency
                            + ig2n._13th_14th_month_contract_currency
                            + ig2n.other_wage_additions_contract_currency
                            + ig2n.backdated_salary_contract_currency
                    end
            when ig2n.invoice_component_type = 'g2n_gross_deductions' then ig2n.g2n_gross_deductions_contract_currency
            else 0

        end as g2n_amount_contract_currency,

        ig2n.funding_amount as g2n_funding_amount,
        ig2n.funding_amount_contract_currency as g2n_funding_amount_contract_currency

    from date_spine
        inner join all_invoices_joined_g2n as ig2n
            on date_spine.first_day_of_month = date_trunc(month, ig2n.invoice_issued_at::date)
        left join dim_contracts as c
            on ig2n.contract_id = c.contract_id
        left join {{ ref('dim_eor_contracts') }} as eorc
            on c.contract_oid = eorc.contract_oid
        inner join {{ ref('dim_legal_entity') }} as le
            on eorc.contract_owning_legal_entity_id = le.legal_entity_id
),

total_component_calculation as (
    select
        contract_oid,
        first_day_of_month,
        invoice_id,
        sum(coalesce(g2n_amount, 0)) as g2n_amount,
        sum(coalesce(g2n_amount_contract_currency, 0)) as g2n_amount_contract_currency
    from reconciliation_in_g2n_currency
    where invoice_component_type != 'total'
    group by all
),

total_component as (
    select
        r.* exclude (g2n_amount, g2n_amount_contract_currency),
        iff(
            r.invoice_component_type = 'total' and r.first_day_of_month >= '2025-02-01',
            t.g2n_amount,
            r.g2n_amount
        ) as g2n_amount,
        iff(
            r.invoice_component_type = 'total' and r.first_day_of_month >= '2025-02-01',
            t.g2n_amount_contract_currency,
            r.g2n_amount_contract_currency
        ) as g2n_amount_contract_currency

    from reconciliation_in_g2n_currency as r
        inner join total_component_calculation as t
            on r.invoice_id = t.invoice_id
),

reconciliation_in_invoice_currency as (
    select
        *,
        -- reconciliation fields
        invoice_component_amount - coalesce(g2n_amount_contract_currency, 0) as diff_invoice_g2n,
        round(diff_invoice_g2n / invoice_currency_fx_rate, 2) as diff_invoice_g2n_usd,
        invoice_component_amount - coalesce(g2n_funding_amount_contract_currency, 0) as diff_invoice_g2n_funding,
        round(diff_invoice_g2n_funding / invoice_currency_fx_rate, 2) as diff_invoice_g2n_funding_usd,

        case
            when diff_invoice_g2n = 0 then 'invoiced_correctly'
            when diff_invoice_g2n > 0 then 'over_invoiced'
            when diff_invoice_g2n < 0 then 'under_invoiced'
        end as reconciliation_status,

        case
            when diff_invoice_g2n_funding = 0 then 'invoiced_correctly'
            when diff_invoice_g2n_funding > 0 then 'over_invoiced'
            when diff_invoice_g2n_funding < 0 then 'under_invoiced'
        end as funding_reconciliation_status

    from total_component
),

deel_internal_contracts as (
    select he.contract_oid
    from {{ ref('dim_deelers_categorization') }} as deeler
        inner join {{ ref('stg_deel_public__hris_employments') }} as he
            on deeler.hris_employment_id = he.hris_employment_id
),

final as (
    select
        --- General fields
        r.unique_key,
        r.first_day_of_month,

        --- Contract fields
        r.contract_id,
        r.contract_oid,

        --- Payroll fields
        r.payroll_legal_entity_id,
        c.client_legal_entity_id,
        r.legal_entity_name,
        le.legal_entity_name as client_entity_name,
        r.payroll_legal_entity_country_code,
        r.g2n_report_id,
        r.g2n_report_item_id,
        r.payroll_event_external_id,
        r.payroll_event_type,
        r.cycle_start_date,
        r.cycle_end_date,
        r.is_entity_validated,
        r.contract_fx_rate,
        r.contract_fx_conversion_date,
        r.contract_fx_destination_currency,
        r.contract_fx_source_currency,

        --- Invoice fields
        r.invoice_id,
        r.invoice_oid,
        r.invoice_currency,
        r.invoice_currency_fx_rate,
        r.is_invoice_paid,
        r.invoice_paid_at,
        r.invoice_issued_at,

        --- Reconciliation fields
        r.invoice_component_type,
        to_decimal(r.invoice_component_amount, 38, 2) as invoice_component_amount,
        to_decimal(r.g2n_amount, 38, 2) as g2n_amount,
        to_decimal(r.g2n_amount_contract_currency, 38, 2) as g2n_amount_contract_currency,
        to_decimal(r.g2n_funding_amount, 38, 2) as g2n_funding_amount,
        to_decimal(r.g2n_funding_amount_contract_currency, 38, 2) as g2n_funding_amount_contract_currency,
        to_decimal(r.diff_invoice_g2n, 38, 2) as diff_invoice_g2n,
        to_decimal(r.diff_invoice_g2n_usd, 38, 2) as diff_invoice_g2n_usd,
        to_decimal(r.diff_invoice_g2n_funding, 38, 2) as diff_invoice_g2n_funding,
        to_decimal(r.diff_invoice_g2n_funding_usd, 38, 2) as diff_invoice_g2n_funding_usd,
        r.reconciliation_status,
        r.funding_reconciliation_status

    from reconciliation_in_invoice_currency as r
        left join deel_internal_contracts as deeler
            on r.contract_oid = deeler.contract_oid
        left join dim_contracts as c
            on r.contract_id = c.contract_id
        left join {{ ref('dim_legal_entity') }} as le
            on c.client_legal_entity_id = le.legal_entity_id
    where deeler.contract_oid is null
)

select *
from final
