-- rpt_eor_reconciliation.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
) }}

/* creating a list of fields to use in WHERE statement in two different CTEs */
{% set hourly_report_types = ['anytime_payroll_fee', 'deposit', 'local_collection_fee', 'management_fee'] %}

/* creating a list of EOR entity ID to be added in report */
/*
     EOR SPAIN = 27644 | EOR CHILE = 27670 | EOR Deel South Africa = 27689
     Deel Korea Ltd = 27673 | EOR Canada = 27672 | EOR BRAZIL = 27639
     EOR RUSSIA = 27638 and 43769 | EOR INDIA = 27692 | EOR Kazakhstan = 45436
     EOR Australia = 27661
*/
{% set validated_eor_entity_id = [
    '27670', '27644', '27689', '27673', '27672', '27639', '27638',
    '43769', '27692', '45436', '27661'
    ] %} -- Todo: add a mapping of EOR ID and Country

with date_spine as (
    select distinct first_day_of_month from {{ ref('dim_date') }}
),

off_cycles as (
    select
        invoice_id,
        contract_id,
        due::date as due_date,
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
        and type in ('{{ hourly_report_types | join("', '") }}')
    group by all
),

fact_invoices as (
    select * from {{ ref('fact_invoices') }}
    where
        is_paid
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
        fact_invoices.currency as invoice_currency,
        fact_invoices.fx_rate as invoice_currency_fx_rate,
        ic.invoice_component_type,
        ic.invoice_component_amount,
        fact_invoices.is_paid as is_invoice_paid,
        fact_invoices.paid_at as invoice_paid_at,
        fact_invoices.issued_at as invoice_issued_at,
        off.invoice_id is not null as is_offycle,
        off.payroll_event_external_id as off_cycle_payroll_event_external_id,
        pc.start_at::date as payment_cycle_start_date,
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

prep_g2n_regular_cycles as (
    select
        ri.*,
        /*
            payroll_event_external_id should be in string format to be used by OFF CYCLE records to join with OFF CYCLE invoices.
            REGULAR records don't use this ID for downstream transformation so it can be kept as a list in string format
        */
        listagg(r.payroll_event_external_id, ' | ') within group (order by r.g2n_created_at asc)
            over (partition by date_trunc(month, r.g2n_created_at), ri.contract_id)
            as payroll_event_external_id,
        pc.payroll_legal_entity_id,
        pc.payroll_legal_entity_country_code,
        pc.payroll_event_type,
        /*
            invoice connects with payment database that is MONTHLY regardless of the G2N generation being MONTHLY or BIWEEKLY.
            Therefore I am adjusting the cycle start date of both cycles to be YYYY-MM-01 and cycle end date to be YYYY-MM-LAST_DAY
             what makes it possible to join downstream with payment and invoice data.
        */
        date_trunc(month, pc.cycle_start_date) as cycle_start_date,
        last_day(pc.cycle_end_date, month) as cycle_end_date
    from {{ ref('gross_to_net_payroll_report_items') }} as ri
        inner join {{ ref('gross_to_net_payroll_reports') }} as r
            on ri.g2n_report_id = r.g2n_report_id
        inner join {{ ref('fact_payroll_cycles') }} as pc
            on r.payroll_event_external_id = pc.payroll_event_id
    where
        pc.payroll_event_type = 'REGULAR'
        and ri.contract_id is not null
),

/*
    CTE to aggregate G2N data to have one line per contract per month. The CTE above prepared BIWEEKLY cycles
    in which the same contract has two cycles in the same month.
*/
g2n_regular_cycles as (
    select
        payroll_event_external_id,
        payroll_legal_entity_id,
        payroll_legal_entity_country_code,
        payroll_event_type,
        cycle_start_date,
        cycle_end_date,
        contract_id,
        contract_oid,
        listagg(g2n_report_id, ' | ') within group (order by g2n_report_id asc) as g2n_report_id,
        array_agg(g2n_report_item_id) within group (order by created_at asc, g2n_report_item_id asc) as g2n_report_item_id,
        sum(base_salary) as base_salary,
        sum(gross_pay) as gross_pay,
        sum(remote_working_expenses) as remote_working_expenses,
        sum(expense_reimbursement_not_taxable) as expense_reimbursement_not_taxable,
        sum(wage_additions___country_specific) as wage_additions___country_specific,
        sum(eor_ops_employer_contributions) as eor_ops_employer_contributions,
        sum(bonus___country_specific) as bonus___country_specific,
        sum(net_addition) as net_addition,
        sum(eor_ops_vacation_accrual_payout) as eor_ops_vacation_accrual_payout,
        sum(total_severance_pay) as total_severance_pay,
        sum(eor_ops_severance_payout) as eor_ops_severance_payout,
        sum(private_medical_insurance) as private_medical_insurance,
        sum(health_and_safety_training) as health_and_safety_training,
        sum(_13th_14th_month) as _13th_14th_month,
        sum(bonus___other) as bonus___other,
        sum(sign_on_bonus) as sign_on_bonus,
        sum(bonus_payment) as bonus_payment,
        sum(taxable_allowance___other) as taxable_allowance___other,
        sum(allowance___other) as allowance___other,
        sum(other_taxes_er) as other_taxes_er,
        sum(er___social_security) as er___social_security,
        sum(health__wellness_allowance) as health__wellness_allowance,
        sum(remote_work_allowance) as remote_work_allowance,
        sum(life_insurance_benefit) as life_insurance_benefit,
        sum(funding_amount) as funding_amount,
        sum(expenses) as expenses,
        sum(healthcare_benefit_in_kind) as healthcare_benefit_in_kind,
        sum(life_insurance) as life_insurance,
        sum(expenses_net) as expenses_net,
        sum(notice_pay) as notice_pay,
        sum(sales_commission_transaction_bonus) as sales_commission_transaction_bonus,
        sum(allianz_health_ins) as allianz_health_ins,
        sum(allianz_life_ins) as allianz_life_ins,
        sum(allowance_txb) as allowance_txb,
        sum(er_rrsp) as er_rrsp,
        sum(car_allowances) as car_allowances,
        sum(fixed_allowance) as fixed_allowance,
        sum(childcare_allowance) as childcare_allowance,
        sum(meal_allowances) as meal_allowances,
        sum(bik_deduction) as bik_deduction,
        sum(net_pay) as net_pay,
        sum(worker_and_contribution) as worker_and_contribution,
        sum(wfh_allowance) as wfh_allowance,
        sum(child_care_and_education_allowance) as child_care_and_education_allowance,
        sum(discretionary_bonus) as discretionary_bonus,
        sum(allowance) as allowance,
        sum(northern_allowance) as northern_allowance,
        sum(bonus) as bonus,
        sum(health__wellness_allowance_allowance) as health__wellness_allowance_allowance,
        sum(other_wage_additions) as other_wage_additions,
        sum(statutory_bonus) as statutory_bonus,
        sum(gross_deduction) as gross_deduction,
        sum(phone_allowance_allowance) as phone_allowance_allowance,
        sum(internet_allowance_allowance) as internet_allowance_allowance

    from prep_g2n_regular_cycles
    group by all
),

/* Some cycles, specially OFF CYCLES can create more than one G2N report item ID per contract per cycle
   The idea to have an  array agg for the field is to keep the data at G2N report level for each contract
    and therefore match the cycle amount from G2N document with invoice amount without duplicating records
*/
g2n_off_cycles as (
    select
        r.payroll_event_external_id,
        pc.payroll_legal_entity_id,
        pc.payroll_legal_entity_country_code,
        pc.payroll_event_type,
        pc.cycle_start_date,
        pc.cycle_end_date,
        ri.contract_id,
        ri.contract_oid,
        ri.g2n_report_id,
        array_agg(ri.g2n_report_item_id) within group (order by ri.created_at asc) as g2n_report_item_id,
        sum(ri.base_salary) as base_salary,
        sum(ri.gross_pay) as gross_pay,
        sum(ri.remote_working_expenses) as remote_working_expenses,
        sum(ri.expense_reimbursement_not_taxable) as expense_reimbursement_not_taxable,
        sum(ri.wage_additions___country_specific) as wage_additions___country_specific,
        sum(ri.eor_ops_employer_contributions) as eor_ops_employer_contributions,
        sum(ri.bonus___country_specific) as bonus___country_specific,
        sum(ri.net_addition) as net_addition,
        sum(ri.eor_ops_vacation_accrual_payout) as eor_ops_vacation_accrual_payout,
        sum(ri.total_severance_pay) as total_severance_pay,
        sum(ri.eor_ops_severance_payout) as eor_ops_severance_payout,
        sum(ri.private_medical_insurance) as private_medical_insurance,
        sum(ri.health_and_safety_training) as health_and_safety_training,
        sum(ri._13th_14th_month) as _13th_14th_month,
        sum(ri.bonus___other) as bonus___other,
        sum(ri.sign_on_bonus) as sign_on_bonus,
        sum(ri.bonus_payment) as bonus_payment,
        sum(ri.taxable_allowance___other) as taxable_allowance___other,
        sum(ri.allowance___other) as allowance___other,
        sum(ri.other_taxes_er) as other_taxes_er,
        sum(ri.er___social_security) as er___social_security,
        sum(ri.health__wellness_allowance) as health__wellness_allowance,
        sum(ri.remote_work_allowance) as remote_work_allowance,
        sum(ri.life_insurance_benefit) as life_insurance_benefit,
        sum(ri.funding_amount) as funding_amount,
        sum(ri.expenses) as expenses,
        sum(ri.healthcare_benefit_in_kind) as healthcare_benefit_in_kind,
        sum(ri.life_insurance) as life_insurance,
        sum(ri.expenses_net) as expenses_net,
        sum(ri.notice_pay) as notice_pay,
        sum(ri.sales_commission_transaction_bonus) as sales_commission_transaction_bonus,
        sum(ri.allianz_health_ins) as allianz_health_ins,
        sum(ri.allianz_life_ins) as allianz_life_ins,
        sum(ri.allowance_txb) as allowance_txb,
        sum(ri.er_rrsp) as er_rrsp,
        sum(ri.car_allowances) as car_allowances,
        sum(ri.fixed_allowance) as fixed_allowance,
        sum(ri.childcare_allowance) as childcare_allowance,
        sum(ri.meal_allowances) as meal_allowances,
        sum(ri.bik_deduction) as bik_deduction,
        sum(ri.net_pay) as net_pay,
        sum(ri.worker_and_contribution) as worker_and_contribution,
        sum(ri.wfh_allowance) as wfh_allowance,
        sum(ri.child_care_and_education_allowance) as child_care_and_education_allowance,
        sum(ri.discretionary_bonus) as discretionary_bonus,
        sum(ri.allowance) as allowance,
        sum(ri.northern_allowance) as northern_allowance,
        sum(ri.bonus) as bonus,
        sum(ri.health__wellness_allowance_allowance) as health__wellness_allowance_allowance,
        sum(ri.other_wage_additions) as other_wage_additions,
        sum(ri.statutory_bonus) as statutory_bonus,
        sum(ri.gross_deduction) as gross_deduction,
        sum(ri.phone_allowance_allowance) as phone_allowance_allowance,
        sum(ri.internet_allowance_allowance) as internet_allowance_allowance

    from {{ ref('gross_to_net_payroll_report_items') }} as ri
        inner join {{ ref('gross_to_net_payroll_reports') }} as r
            on ri.g2n_report_id = r.g2n_report_id
        inner join {{ ref('fact_payroll_cycles') }} as pc
            on r.payroll_event_external_id = pc.payroll_event_id
    where
        pc.payroll_event_type = 'OFFCYCLE'
        and ri.contract_id is not null
    group by all
),

/* joining G2N and invoice for REGULAR cycles */
invoice_joined_regular_g2n as (
    select
        i.*,
        g2nrc.* exclude (contract_id)
    from invoice_regular_cycle as i
        left join g2n_regular_cycles as g2nrc
            on
                i.contract_id = g2nrc.contract_id
                and i.payment_cycle_end_date = g2nrc.cycle_end_date
),

/* joining G2N and invoice for OFF CYCLES */
invoice_g2n_off_cycles as (
    select
        i.*,
        g2noc.* exclude (contract_id)
    from invoice_off_cycle as i
        left join g2n_off_cycles as g2noc
            on
                i.contract_id = g2noc.contract_id
                and i.off_cycle_payroll_event_external_id = g2noc.payroll_event_external_id
),

/* joining all data, regular and off cycle, in one cte */
all_invoices_joined_g2n as (
    select * from invoice_joined_regular_g2n
    union all
    select * from invoice_g2n_off_cycles
),

/* creating reconciliation fields, comparing invoice with g2n */
reconciliation as ( -- TODO: separate offcycle from regular cycle logic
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
        case
            when
                ig2n.invoice_component_type = 'total'
                then
                    case
                        when ig2n.payroll_legal_entity_id = '27673'
                            then
                                ig2n.eor_ops_employer_contributions
                                + ig2n.gross_pay -- gross pay = base salary + other additions; for offcycles gross pay should be calculated using other components
                                + ig2n.expenses_net
                                + ig2n.health_and_safety_training
                                + ig2n.allianz_health_ins
                                - ig2n.bik_deduction
                        when ig2n.payroll_legal_entity_id = '27644' and ig2n.payroll_event_type = 'OFFCYCLE' then ig2n.base_salary
                        else
                            iff(
                                ig2n.eor_ops_employer_contributions > 0,
                                ig2n.eor_ops_employer_contributions,
                                ig2n.er___social_security + ig2n.other_taxes_er
                            )
                            + ig2n.gross_pay -- gross pay = base salary + other additions; for offcycles gross pay should be calculated using other components
                            + ig2n.net_addition
                            + ig2n.remote_working_expenses
                            + ig2n.expenses_net
                            + ig2n.expense_reimbursement_not_taxable
                            + ig2n.health_and_safety_training
                            + ig2n.healthcare_benefit_in_kind
                            + ig2n.life_insurance
                            - ig2n.gross_deduction
                            - ig2n.remote_work_allowance -- it is counted inside gross pay
                    end
            when ig2n.invoice_component_type = 'allowance'
                then
                    case
                        when ig2n.payroll_legal_entity_id = '27672' then ig2n.allowance_txb
                        when ig2n.payroll_legal_entity_id = '27644' then ig2n.allowance___other
                        when
                            ig2n.payroll_legal_entity_id = '27639'
                            then
                                ig2n.wfh_allowance
                                + ig2n.allowance
                                + ig2n.child_care_and_education_allowance
                                + ig2n.discretionary_bonus
                                + ig2n.allowance___other
                        when
                            ig2n.payroll_legal_entity_id = '27673'
                            then ig2n.car_allowances + ig2n.allowance___other + ig2n.fixed_allowance + ig2n.childcare_allowance + ig2n.meal_allowances
                        when
                            ig2n.payroll_legal_entity_id in ('27638', '43769')
                            then ig2n.northern_allowance + ig2n.allowance___other + ig2n.health__wellness_allowance_allowance
                        when
                            ig2n.payroll_legal_entity_id = '27661'
                            then
                                ig2n.taxable_allowance___other
                                + ig2n.allowance___other
                                + ig2n.car_allowances
                                + ig2n.health__wellness_allowance_allowance
                                + ig2n.phone_allowance_allowance
                                + ig2n.internet_allowance_allowance
                        else
                            ig2n.remote_working_expenses
                            + ig2n.net_addition
                            + ig2n.taxable_allowance___other
                            + ig2n.allowance___other
                            + ig2n.car_allowances
                    end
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
                    case
                        when ig2n.payroll_legal_entity_id = '27644' and ig2n.payroll_event_type = 'OFFCYCLE' then ig2n.base_salary
                        when
                            ig2n.payroll_legal_entity_id = '27661' and ig2n.allowance___other < 0
                            then ig2n.expense_reimbursement_not_taxable + ig2n.expenses + ig2n.expenses_net + ig2n.allowance___other
                        else ig2n.expense_reimbursement_not_taxable + ig2n.expenses + ig2n.expenses_net
                    end
            when ig2n.invoice_component_type = 'work' then ig2n.base_salary
            when ig2n.invoice_component_type = 'bonus'
                then
                    case
                        when
                            ig2n.payroll_legal_entity_id = '27670' and date_spine.first_day_of_month >= '2024-04-01'
                            then ig2n.bonus___country_specific + ig2n.bonus___other + ig2n.bonus_payment
                        when ig2n.payroll_legal_entity_id = '27672' and ig2n.payroll_event_type = 'OFFCYCLE' then ig2n.gross_pay
                        when ig2n.payroll_legal_entity_id = '27644' and ig2n.payroll_event_type = 'OFFCYCLE' then ig2n.base_salary
                        -- sign_on_bonus is showing as bonus in invoice for RUSSIA EOR
                        when
                            ig2n.payroll_legal_entity_id in ('27638', '43769')
                            then ig2n.bonus + ig2n.sign_on_bonus + ig2n.bonus___other + ig2n.bonus_payment
                        when ig2n.payroll_legal_entity_id = '27692' then ig2n.other_wage_additions + ig2n.statutory_bonus
                        else ig2n.bonus___country_specific + ig2n.bonus___other + ig2n.bonus_payment + ig2n.sales_commission_transaction_bonus
                    end
            when ig2n.invoice_component_type = 'health_allowance'
                then
                    case
                        when ig2n.payroll_legal_entity_id = '27673' then ig2n.allianz_health_ins
                        else ig2n.private_medical_insurance + ig2n.health__wellness_allowance + ig2n.healthcare_benefit_in_kind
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
            when ig2n.invoice_component_type = 'g2n_employer_contributions' then ig2n.eor_ops_employer_contributions
            when ig2n.invoice_component_type = 'g2n_worker_tax_and_contributions' then ig2n.worker_and_contribution
            else 0

        end as g2n_amount,

        ig2n.funding_amount as g2n_funding_amount,

        ig2n.invoice_component_amount - coalesce(g2n_amount, 0) as diff_invoice_g2n,
        round(diff_invoice_g2n / ig2n.invoice_currency_fx_rate, 2) as diff_invoice_g2n_usd,

        ig2n.invoice_component_amount - coalesce(g2n_funding_amount, 0) as diff_invoice_g2n_funding,
        round(diff_invoice_g2n_funding / ig2n.invoice_currency_fx_rate, 2) as diff_invoice_g2n_funding_usd,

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

    from date_spine
        inner join all_invoices_joined_g2n as ig2n
            on date_spine.first_day_of_month = date_trunc(month, ig2n.invoice_issued_at::date)
        left join {{ ref('dim_contracts') }} as c
            on ig2n.contract_id = c.contract_id
        left join {{ ref('dim_eor_contracts') }} as eorc
            on c.contract_oid = eorc.contract_oid
        inner join {{ ref('dim_legal_entity') }} as le
            on eorc.contract_owning_legal_entity_id = le.legal_entity_id
),

final as (
    select
        --- General fields
        unique_key,
        first_day_of_month,

        --- Contract fields
        contract_id,
        contract_oid,

        --- Payroll fields
        payroll_legal_entity_id,
        legal_entity_name,
        payroll_legal_entity_country_code,
        g2n_report_id,
        g2n_report_item_id,
        payroll_event_external_id,
        payroll_event_type,
        cycle_start_date,
        cycle_end_date,
        is_entity_validated,

        --- Invoice fields
        invoice_id,
        invoice_oid,
        invoice_currency,
        invoice_currency_fx_rate,
        is_invoice_paid,
        invoice_paid_at,
        invoice_issued_at,

        --- Reconciliation fields
        invoice_component_type,
        to_decimal(invoice_component_amount, 38, 2) as invoice_component_amount,
        to_decimal(g2n_amount, 38, 2) as g2n_amount,
        to_decimal(g2n_funding_amount, 38, 2) as g2n_funding_amount,
        to_decimal(diff_invoice_g2n, 38, 2) as diff_invoice_g2n,
        to_decimal(diff_invoice_g2n_usd, 38, 2) as diff_invoice_g2n_usd,
        to_decimal(diff_invoice_g2n_funding, 38, 2) as diff_invoice_g2n_funding,
        to_decimal(diff_invoice_g2n_funding_usd, 38, 2) as diff_invoice_g2n_funding_usd,
        reconciliation_status,
        funding_reconciliation_status

    from reconciliation
)

select *
from final
