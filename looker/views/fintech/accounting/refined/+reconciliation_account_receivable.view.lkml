include: "../base/reconciliation_account_receivable.view.lkml"
view: +reconciliation_account_receivable {

##################
#---VIEW ADMIN---#
##################

## Owner: Janmot Antonin
## Created date:11/11/24;;
## Updated date:11/11/24;;


##################
#---PARAMETERS---#
##################

#{
  parameter: min_date_parameter {
    type: date
    group_label: "Date Filter Parameters"
    description: "Use this field to select the minimum date to include."
  }

  parameter: max_date_parameter {
    type: date
    group_label: "Date Filter Parameters"
    description: "Use this field to select the maximum date to include."
  }

  parameter: age_as_of_date_parameter {
    type: date
    group_label: "Aging Parameters"
    description: "Use this field to select the maximum aging date parameter."
  }

  parameter: snapshot_date_parameter {
    type: date
    group_label: "Snapshot Parameters"
    description: "Use this field to select the snapshot date"
  }

  parameter: report_type_parameter {
    type: string
    default_value: "live"
    allowed_value: {
      label: "live"
      value: "live"
    }
    allowed_value: {
      label: "snapshot"
      value: "snapshot"
    }
    group_label: "Snapshot Parameters"
    description: "Indicates if data are coming from live or snapshots."
  }

#}


############
#---SETS---#
############

#{
  set: detail {
    fields: [
        invoice_id,
        netsuite_invoice_id,
        netsuite_array_journal_entry_id,
        contract_id,
        organization_id,
        sender_legal_entity_id,
        sender_organization_id,
        recipient_legal_entity_id,
        shield_child_invoice_id,
        invoice_id_source,
        netsuite_invoice_type,
        status,
        currency,
        invoice_type,
        payment_method,
        contract_type,
        contract_type_main,
        contract_owning_legal_entity_country,
        contract_name,
        organization_name,
        legal_company_name_clean,
        sender_legal_entity_name,
        recipient_legal_entity_name,
        parent_deel_organization_type,
        parent_status,
        parent_fintech_invoice_payment_status,
        parent_fintech_client_payment_invoice_type,
        parent_fintech_is_payment_with_client_balance,
        adjusted_parent_deel_organization_type,
        adjusted_parent_status,
        adjusted_parent_fintech_invoice_payment_status,
        days_due_to_paid,
        aging_category,
        source_platform_and_netsuite,
        match_case_description,
        platform_amount_usd,
        platform_amount_lc,
        platform_ar_amount_usd,
        platform_ar_amount_lc,
        netsuite_amount_max_date_usd,
        netsuite_amount_max_date_lc,
        is_written_off,
        is_shield_invoice,
        has_netsuite_transaction_before_max_date,
        is_fx_reval_before_max_date,
        issued_raw,
        paid_raw,
        updated_raw,
        parent_transaction_created_raw,
        parent_paid_raw,
        due_date,
        parent_due_date,
        adjusted_parent_transaction_created_raw,
        adjusted_parent_paid_raw,
        credit_note_after_max_date_issued_raw
    ]
  }
#}

  dimension: is_snapshot_record_eligible {
    type: yesno
    description: "Describes if the snapshot filter is eligible."
    group_label: "Snapshot Booleans"
    sql: ({% parameter report_type_parameter %} = 'snapshot'
            and {% parameter snapshot_date_parameter %} >= ${dbt_valid_from_raw}
            and (${dbt_valid_to_raw} is null or {% parameter snapshot_date_parameter %} < ${dbt_valid_to_raw})) ;;
  }

  dimension: is_snapshot_filter_active {
    type: yesno
    description: "Filter to define if the snapshot filter is active"
    group_label: "Snapshot Booleans"
    sql: case
            when {% parameter report_type_parameter %} = 'live' and ${report_type} = 'live' then true
            when {% parameter report_type_parameter %} = 'snapshot' and ${is_snapshot_record_eligible} then true
         end ;;
  }

  measure: min_from_snapshot_raw {
    type: date_time
    description: "Minimum snapshot date"
    group_label: "Snapshot Timestamps"
    sql: min(${dbt_valid_from_raw}) ;;
  }

  measure: max_from_snapshot_raw {
    type: date_time
    description: "Minimum snapshot date"
    group_label: "Snapshot Timestamps"
    sql: max(${dbt_valid_from_raw}) ;;
  }

  measure: min_updated_raw {
    type: date_time
    description: "Maximum updated timestamp"
    group_label: "Snapshot Timestamps"
    sql: min(${dbt_updated_raw}) ;;
  }

  measure: max_updated_raw {
    type: date_time
    description: "Minimum updated timestamp"
    group_label: "Snapshot Timestamps"
    sql: max(${dbt_updated_raw}) ;;
  }

  measure: credit_note_after_min_date {
    type: date_time
    description: "Credit note issued timestamp after min date"
    group_label: "Dynamic fields"
    sql: min(${credit_note_after_max_date_issued_raw}) ;;
  }

  dimension: serialized_max_date_parameter {
    type: string
    group_label: "Dynamic fields"
    description: "Max date parameter with underscore"
    sql: {% assign clean_max_date = max_date_parameter._parameter_value | date: "%Y_%m_%d" %} {{ clean_max_date }};;
  }

  dimension: has_netsuite_transaction_before_max_date  {
    type: yesno
    group_label: "Dynamic fields"
    description: "Boolean reporting has_netsuite_transaction_before_YYYY_MM_DD at max date defined in the parameters."
    sql: ${TABLE}.has_netsuite_transaction_before_${serialized_max_date_parameter};;
    drill_fields: [detail*]
  }

  dimension: is_fx_reval_before_max_date {
    type: yesno
    group_label: "Dynamic fields"
    description: "Boolean indicating if this transaction is an fx revaluation posted before max date."
    sql: ${netsuite_fx_reevaluation_posting_date} < {% parameter max_date_parameter %} and ${netsuite_fx_reevaluation_reversal_date} >= {% parameter max_date_parameter %}  ;;
    drill_fields: [detail*]
  }

  dimension: netsuite_amount_max_date_usd  {
    type: number
    group_label: "Dynamic fields"
    description: "Netsuite amount from  netsuite_amount_YYYY_MM_DD_usd at max date defined in the parameters."
    sql: ${TABLE}.netsuite_amount_${serialized_max_date_parameter}_usd ;;
    drill_fields: [detail*]
  }

  dimension: netsuite_amount_max_date_lc  {
    type: number
    group_label: "Dynamic fields"
    description: "Netsuite amount from  netsuite_amount_YYYY_MM_DD_lc at max date defined in the parameters."
    sql: ${TABLE}.netsuite_amount_${serialized_max_date_parameter}_lc ;;
    drill_fields: [detail*]
  }

  dimension_group: credit_note_after_max_date_issued  {
    type: time
    group_label: "Dynamic fields"
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    description: "Credited invoice timestamp from credit_note_after_YYYY_MM_DD_issued_at at max date defined in the parameters."
    sql: ${TABLE}.credit_note_after_${serialized_max_date_parameter}_issued_at ;;
    drill_fields: [detail*]
  }

  dimension: is_platform_ar_static_filter{
    type: yesno
    group_label: "Boolean - Platform AR Definition"
    description: "Indicates if the invoice can be considered as platform_ar"
    sql: case
          when
            (
              ((${status} in ('paid','processing', 'pending')) or (${status} = 'credited' and ${credit_note_after_max_date_issued_date} >= {% parameter max_date_parameter %}) or (${status} = 'refunded'))
                and iff(${invoice_type} = 'PAYMENT' and ${contract_type_main} = 'ic', true, false) = false -- IC Payments are booked at payments, so they should never be AR.
                and iff(${contract_id} = -208, true, false) = false -- SaaS fees are booked at payments, so they should never be AR.
                and iff(${contract_id} in (-217, -229, -232) and ${invoice_type} = 'PAYMENT', true, false) = false -- Fees are not booked in AR
                and iff(${invoice_type} = 'SHIELD_DEPOSIT' and ${payment_method} = 'internal', true, false) = false -- We do not book Shield Deposit we do not display to the customer
                and iff(${invoice_type} = 'SHIELD_DEPOSIT' and ${status} = 'pending', true, false) = false -- We do not book pending Shield Deposit
                and (${invoice_type} not in ('MISSING_SAAS_FEE', 'PAYMENT_PROCESSING_FEE', 'PREPAID_FUNDING_STATEMENT', 'GP_FUNDING_STATEMENT', 'GP_DEPOSIT_STATEMENT', 'CREDIT_NOTE', 'PREPAID_BILLING', 'PREPAID_BILLING_FUNDING_STATEMENT', 'EOR_FUNDING_STATEMENT', 'US_PAYROLL_FUNDING_STATEMENT', 'PEO_FUNDING_STATEMENT')) -- We do not book funding statements. Credit notes are considered as the original credited invoice
                and iff(${legal_company_name_clean} = 'test', true, false) = false -- We do not book companies tagged as test
                and iff(${platform_amount_usd} = 0, true, false) = false
              )
            then true
            else false
        end;;
    drill_fields: [detail*]
  }

  dimension: is_tms_unpaid_static_filter{
    type: yesno
    description: "Indicates if the invoice can be considered as tms_unpaid"
    group_label: "Boolean - Platform AR Definition"
    sql: case
          when
            (
              ${adjusted_parent_status} = 'paid' -- We consider invoices marked as paid on platform but not paid from a tms standpoints.
                and ${adjusted_parent_fintech_invoice_payment_status} = 'unpaid'
                and ${adjusted_parent_deel_organization_type} = 'deel_external'
                and ${organization_id} != 28167 -- Organization with issues
                and ${shield_child_invoice_id} is null -- We do not book the invoice between deel & the contractor
                and iff(${legal_company_name_clean} = 'test', true, false) = false -- We  do not book companies tagged as test
            )
            then true
            else false
        end;;
    drill_fields: [detail*]
  }

  dimension: is_tms_unpaid_shield_static_filter {
    type: yesno
    description: "Indicates if the invoice can be considered as tms_unpaid"
    group_label: "Boolean - Platform AR Definition"
    sql: case
          when
            (
              ${parent_fintech_invoice_payment_status} = 'unpaid'
                and ${parent_deel_organization_type} = 'deel_external'
                and ${organization_id} != 28167 -- Organization with issues
                and ${is_shield_invoice} = true -- We do not book the invoice between deel & the contractor
                and iff(${legal_company_name_clean} = 'test', true, false) = false -- We  do not book companies tagged as test
            )
            then true
            else false
        end;;
    drill_fields: [detail*]
  }

  dimension: is_platform_ar_platform_unpaid_time_filter{
    type: yesno
    group_label: "Boolean - Platform AR Definition"
    description: "Indicates if the invoice can be considered as platform_unpaid depending on time filter."
    sql: case
          when
            (
              (${paid_raw} is null or ${paid_raw} >= {% parameter max_date_parameter %})
                and (${issued_raw} < {% parameter max_date_parameter %})
                and (${issued_raw} >= coalesce({% parameter min_date_parameter %}, '2021-01-01')) -- No NS entries before 2021
            )
          then true
          else false
      end;;
    drill_fields: [detail*]
  }


  dimension: is_tms_paid_after_date_time_filter{
    type: yesno
    group_label: "Boolean - Platform AR Definition"
    description: "Indicates if the invoice can be considered as tms_paid_after_date depending on time filter."
    sql: case
          when
            (
              (${parent_transaction_created_raw} >= {% parameter max_date_parameter %})
                and (${issued_raw} < {% parameter max_date_parameter %})
                and (${issued_raw} >= coalesce({% parameter min_date_parameter %}, '2021-01-01')) -- No NS entries before 2021
            )
          then true
          else false
      end;;
    drill_fields: [detail*]
  }


  dimension: is_tms_unpaid_time_filter{
    type: yesno
    group_label: "Boolean - Platform AR Definition"
    description: "Indicates if the invoice can be considered as tms_unpaid depending on time filter."
    sql: case
          when
            (
              (${adjusted_parent_paid_raw} < {% parameter max_date_parameter %})
                and (${adjusted_parent_paid_raw} >= coalesce({% parameter min_date_parameter %}, '2021-01-01'))
                and (${issued_raw} >= coalesce({% parameter min_date_parameter %}, '2021-01-01')) -- No NS entries before 2021
            )
          then true
          else false
      end;;
    drill_fields: [detail*]
  }

  dimension: is_tms_unpaid_shield_time_filter{
    type: yesno
    group_label: "Boolean - Platform AR Definition"
    description: "Indicates if the invoice can be considered as tms_unpaid_shield depending on time filter."
    sql: case
          when
            (
              (${parent_paid_raw} < {% parameter max_date_parameter %})
                and (${parent_paid_raw} >= coalesce({% parameter min_date_parameter %}, '2021-01-01'))
                and (${issued_raw} >= coalesce({% parameter min_date_parameter %}, '2021-01-01')) -- No NS entries before 2021
            )
          then true
          else false
      end;;
    drill_fields: [detail*]
  }

  dimension: source_platform_ar {
    type:  string
    group_label: "AR Definition"
    description: "Category of the platform ar if it's part of AR."
    sql:
      case
        when ${is_platform_ar_static_filter} = true and ${is_platform_ar_platform_unpaid_time_filter} = true then 'platform_unpaid'
        when ${is_platform_ar_static_filter} = true and ${is_tms_paid_after_date_time_filter} = true then 'tms_paid_after_date'
        when ${is_tms_unpaid_static_filter} = true and ${is_tms_unpaid_time_filter} = true then 'tms_unpaid'
        when ${is_tms_unpaid_shield_static_filter} = true and ${is_tms_unpaid_shield_time_filter} = true then 'tms_unpaid_shield'
        else 'not_ar_at_date'
      end ;;
    drill_fields: [detail*]
  }

  dimension: is_platform_ar {
    type: yesno
    group_label: "AR Definition"
    description: "Boolean indicating if the invoice is considered as platform AR."
    sql: case
        when ${source_platform_ar} in ('platform_unpaid', 'tms_paid_after_date', 'tms_unpaid', 'tms_unpaid_shield') then true
        else false
      end;;
    drill_fields: [detail*]
  }

  dimension: is_platform_or_netsuite_ar {
    type: yesno
    group_label: "AR Definition"
    description: "Boolean indicating if the invoice is platform AR or has any transaction in Netsuite before max date"
    sql: ${is_platform_ar} or (${has_netsuite_transaction_before_max_date} and ${netsuite_amount_max_date_usd} != 0) or ${is_fx_reval_before_max_date}  ;;
    drill_fields: [detail*]
  }

  dimension: source_platform_and_netsuite {
    type: string
    group_label: "AR Definition"
    description: "Source of the record both from Platform and Netsuite standpoint"
    sql:
      case
        when ${is_platform_ar} = true then concat('child__', ${source_platform_ar})
        when ${netsuite_fx_reevaluation_unique_id} is not null then 'fx_reval'
        else ${netsuite_invoice_type}
      end ;;
    drill_fields: [detail*]
  }

  dimension: platform_ar_amount_lc {
    type: number
    group_label: "Amounts"
    sql: iff(${source_platform_ar} != 'not_ar_at_date' and ${source_platform_and_netsuite} != 'child', ${platform_amount_lc}, null) ;;
    value_format_name: decimal_2
    description: "Platform - Total local currency amount of AR."
    drill_fields: [detail*]
  }

  dimension: platform_ar_amount_usd {
    type: number
    group_label: "Amounts"
    sql: iff(${source_platform_ar} != 'not_ar_at_date' and ${source_platform_and_netsuite} != 'child', ${platform_amount_usd}, null) ;;
    value_format_name: decimal_2
    description: "Platform - Total local currency amount of AR."
    drill_fields: [detail*]
  }

  dimension: diff_platform_minus_netsuite_max_date_lc {
    type: number
    group_label: "Amounts"
    sql: ${platform_amount_lc} + ${netsuite_amount_max_date_lc} ;;
    value_format_name: decimal_2
    description: "Difference between platform and netsuite at max date in LC."
    drill_fields: [detail*]
  }

  dimension: abs_diff_platform_minus_netsuite_max_date_lc {
    type: number
    group_label: "Amounts"
    sql: abs(abs(${platform_amount_lc}) - abs(${netsuite_amount_max_date_lc})) ;;
    value_format_name: decimal_2
    description: "Absolute difference between platform and netsuite at max date in LC."
    drill_fields: [detail*]
  }

  dimension: diff_platform_minus_netsuite_max_date_usd {
    type: number
    group_label: "Amounts"
    sql: ${platform_amount_usd} + ${netsuite_amount_max_date_usd} ;;
    value_format_name: decimal_2
    description: "Difference between platform and netsuite at max date in USD."
    drill_fields: [detail*]
  }

  dimension: abs_diff_platform_minus_netsuite_max_date_usd {
    type: number
    group_label: "Amounts"
    sql: abs(abs(${platform_amount_usd}) - abs(${netsuite_amount_max_date_usd})) ;;
    value_format_name: decimal_2
    description: "Absolute difference between platform and netsuite at max date in USD."
    drill_fields: [detail*]
  }

  dimension: is_lc_amount_approximate_match {
    type: yesno
    group_label: "Comparative metrics"
    description: "Boolean indicating if the invoice is platform AR or has any transaction in Netsuite before max date"
    sql: ${abs_diff_platform_minus_netsuite_max_date_lc} < 1 ;;
    drill_fields: [detail*]
  }

  dimension: is_usd_amount_1_percent_match {
    type: yesno
    group_label: "Comparative metrics"
    description: "Boolean indicating if both invoice and platform have a difference lower than 1%"
    sql: div0(${abs_diff_platform_minus_netsuite_max_date_usd}, abs(${platform_amount_usd})) <= 0.01 ;;
    drill_fields: [detail*]
  }

  dimension: is_usd_amount_10_percent_match {
    type: yesno
    group_label: "Comparative metrics"
    description: "Boolean indicating if both invoice and platform have a difference lower than 10%"
    sql: div0(${abs_diff_platform_minus_netsuite_max_date_usd}, abs(${platform_amount_usd})) <= 0.1 ;;
    drill_fields: [detail*]
  }

  dimension: match_case_description {
    type: string
    group_label: "Comparative metrics"
    description: "Match case describing the difference between platform and netsuite."
    drill_fields: [detail*]
    sql: case
            when ${is_platform_ar} = false then null
            when (${has_netsuite_transaction_before_max_date} = false or ${netsuite_invoice_id} is null)  then
                case
                    when ${sender_organization_id} in (37295, 25271, 50552, 3677, 37294, 25267, 37307)
                        then 'Case 1: Platform Only | Difference explainable | Partners'
                    when ${contract_id} = -217 -- Outstanding balance
                        then 'Case 1: Platform Only | Difference explainable | Outstanding balance'
                    when ${status} = 'credited' -- Credited invoices
                        then 'Case 1: Platform Only | Difference explainable | Credited invoices'
                    when ${is_written_off} = True  -- Write offs
                        then 'Case 1: Platform Only | Difference explainable | Write Off'
                    when ${contract_type} = 'eor' and ${contract_owning_legal_entity_country} != 'US' and issued_at < '2023-01-01'
                        then 'Case 1: Platform Only | Difference explainable | Non-US not integrated subs before 2023-01-01'
                    when ${contract_type} = 'eor' and ${contract_owning_legal_entity_country} in ('JP', 'MX')
                        then 'Case 1: Platform Only | Difference explainable | Japan & Mexico not integrated subs'
                    when coalesce(${parent_transaction_created_raw}, ${adjusted_parent_transaction_created_raw}) <= {% parameter max_date_parameter %}
                        then 'Case 1: Platform Only | Difference explainable | TMS Reconciliation error'
                    when ${sender_organization_id} is null
                        then 'Case 1: Platform Only | Difference explainable | Sender organization ID null'
                    when ${sender_legal_entity_id} in (59434, 59435, 59449, 59441, 59571)
                        then 'Case 1: Platform Only | Difference explainable | Sender legal entity PayG'
                    else 'Case 1: Platform Only | Unexplained difference'
                end
            when ${is_usd_amount_10_percent_match} = false then
                case
                    when ${sender_organization_id} in (37295, 25271, 50552, 3677, 37294, 25267, 37307)
                         then 'Case 2: USD amount not matching (diff > 10%) | Difference explainable | Partners'
                    when ${is_written_off} = True  -- Write offs
                        then 'Case 2: USD amount not matching (diff > 10%) | Difference explainable | Write Off'
                    when coalesce(${parent_transaction_created_raw}, ${adjusted_parent_transaction_created_raw}) <= {% parameter max_date_parameter %}
                        then 'Case 2: USD amount not matching (diff > 10%) | Difference explainable | TMS Reconciliation error'
                    when ${sender_organization_id} is null
                        then 'Case 2: USD amount not matching (diff > 10%) | Difference explainable | Sender organization ID null'
                    when ${parent_fintech_client_payment_invoice_type} in ('one invoice many transactions - same currency multiple accounts',
                                                                                'one invoice many transactions - same account',
                                                                                'many invoices many transaction',
                                                                                'one invoice many transactions - multiple currencies',
                                                                                'many invoices many transactions - same currency multiple accounts')
                        then 'Case 2: USD amount not matching (diff > 10%) | Difference explainable | Difference on parent level | Many to many relationship'
                    when ${parent_fintech_is_payment_with_client_balance} = true
                        then 'Case 2: USD amount not matching (diff > 10%) | Difference explainable | Difference on parent level | Payment with client balance'
                    else 'Case 2: USD amount not matching (diff > 10%) | Unexplained difference'
                end
            when ${is_usd_amount_1_percent_match} = false then
                case
                    when ${sender_organization_id} in (37295, 25271, 50552, 3677, 37294, 25267, 37307)
                         then 'Case 2: USD amount not matching (10% > diff > 1%) | Difference explainable | Partners'
                    when ${is_written_off} = True  -- Write offs
                        then 'Case 2: USD amount not matching (10% > diff > 1%) | Difference explainable | Write Off'
                    when coalesce(${parent_transaction_created_raw}, ${adjusted_parent_transaction_created_raw}) <= {% parameter max_date_parameter %}
                        then 'Case 2: USD amount not matching (10% > diff > 1%) | Difference explainable | Reconciliation error, money max date'
                    when ${sender_organization_id} is null
                        then 'Case 2: USD amount not matching (10% > diff > 1%) | Difference explainable | Sender organization ID null'
                    else 'Case 2: USD amount not matching (10% > diff > 1%) | Unexplained difference'
                end
            else 'Case 4: USD amount matching'
        end ;;
  }

  dimension: days_due_to_paid {
    type: number
    group_label: "Aging metrics"
    sql: case
            when ${source_platform_ar} = 'platform_unpaid' then datediff('day', coalesce(${due_date}, ${parent_due_date}, ${issued_raw}), least(coalesce(${paid_raw}, current_date()), {% parameter age_as_of_date_parameter %}))
            when ${source_platform_ar} = 'tms_paid_after_date' then datediff('day', coalesce(${due_date}, ${parent_due_date}, ${issued_raw}), least(coalesce(${parent_transaction_created_raw}, current_date()), {% parameter age_as_of_date_parameter %}))
            when ${source_platform_ar} = 'tms_unpaid' then datediff('day', coalesce(${due_date}, ${parent_due_date}, ${issued_raw}), least(coalesce(${adjusted_parent_paid_raw}, current_date()), {% parameter age_as_of_date_parameter %}))
            when ${source_platform_ar} = 'tms_unpaid_shield' then datediff('day', coalesce(${due_date}, ${parent_due_date}, ${issued_raw}), least(coalesce(${parent_paid_raw}, current_date()), {% parameter age_as_of_date_parameter %}))
         end ;;
    description: "Number of days between due date and payment."
    drill_fields: [detail*]
  }

  dimension: aging_category {
    type: string
    group_label: "Aging metrics"
    sql: case
            when coalesce(${due_date}, ${parent_due_date}, ${issued_raw}) is null then '07. Missing due date'
            when ${days_due_to_paid} < 0 then '01. < 0 - Current'
            when ${days_due_to_paid} <= 30 then '02. 0-30'
            when ${days_due_to_paid} <= 60 then '03. 31-60'
            when ${days_due_to_paid} <= 90 then '04. 61-90'
            when ${days_due_to_paid} > 90 then '05. 90+'
            else '06. Others'
         end ;;
    description: "Agging categories based on days due to paid."
    drill_fields: [detail*]
  }

  dimension: not_explained_diff_amount_usd {
    type: number
    group_label: "Amounts"
    value_format_name: decimal_2
    sql: iff(${match_case_description} like '%Unexplained difference%',  coalesce(${netsuite_amount_max_date_usd}, 0) - coalesce(${platform_amount_usd}, 0), null) ;;
    description: "Platform amount with unexplained difference in USD"
    drill_fields: [detail*]
  }

  dimension: not_explained_diff_amount_lc {
    type: number
    group_label: "Amounts"
    value_format_name: decimal_2
    sql: iff(${match_case_description} like '%Unexplained difference%',  coalesce(${netsuite_amount_max_date_lc}, 0) - coalesce(${platform_amount_lc}, 0), null) ;;
    description: "Platform amount with unexplained difference in LC"
    drill_fields: [detail*]
  }

#################
#--- MEASURES ---#
#################

#{

  measure: total_platform_amount_lc {
    type: sum
    group_label: "Platform"
    sql: ${platform_amount_lc} ;;
    value_format_name: decimal_2
    description: "Platform - Total local currency amount of the invoice."
    drill_fields: [detail*]
  }

  measure: total_platform_amount_usd {
    type: sum
    group_label: "Platform"
    sql: ${platform_amount_usd} ;;
    value_format_name: decimal_2
    description: "Platform - Total USD amount of the invoice."
    drill_fields: [detail*]
  }

  measure: total_platform_ar_amount_lc {
    type: sum
    group_label: "Platform"
    sql: ${platform_ar_amount_lc} ;;
    value_format_name: decimal_2
    description: "Platform - Total local currency amount of AR"
    drill_fields: [detail*]
  }

  measure: total_platform_ar_amount_usd {
    type: sum
    group_label: "Platform"
    sql: ${platform_ar_amount_usd} ;;
    value_format_name: decimal_2
    description: "Platform - Total USD amount of AR"
    drill_fields: [detail*]
  }

  measure: total_netsuite_amount_max_date_usd {
    type: sum
    group_label: "Netsuite"
    sql: ${netsuite_amount_max_date_usd} ;;
    value_format_name: decimal_2
    description: "Netsuite - Total USD amount of the open invoice."
    drill_fields: [detail*]
  }

  measure: total_netsuite_amount_max_date_lc {
    type: sum
    group_label: "Netsuite"
    sql: ${netsuite_amount_max_date_lc} ;;
    value_format_name: decimal_2
    description: "Netsuite - Total USD amount of the open invoice."
    drill_fields: [detail*]
  }

  measure: total_netsuite_balance_amount_max_date_usd {
    type: sum
    group_label: "Netsuite"
    sql: coalesce(${netsuite_amount_max_date_usd}, ${netsuite_fx_reevaluation_usd_amount}) ;;
    value_format_name: decimal_2
    description: "Netsuite - Total USD amount of netsuite balance (AR + Fx Reval)"
    drill_fields: [detail*]
  }

  measure: total_diff_platform_minus_netsuite_max_date_usd {
    type: sum
    group_label: "Differences"
    sql: ${diff_platform_minus_netsuite_max_date_usd} ;;
    value_format_name: decimal_2
    description: "Total Diff LC amount between platform and netsuite."
    drill_fields: [detail*]
  }

  measure: total_diff_platform_minus_netsuite_max_date_lc {
    type: sum
    group_label: "Differences"
    sql: ${diff_platform_minus_netsuite_max_date_lc} ;;
    value_format_name: decimal_2
    description: "Total Diff LC amount between platform and netsuite."
    drill_fields: [detail*]
  }

  measure: total_abs_diff_platform_minus_netsuite_max_date_usd {
    type: sum
    group_label: "Differences"
    sql: ${abs_diff_platform_minus_netsuite_max_date_usd} ;;
    value_format_name: decimal_2
    description: "Total Absolute Diff USD amount between platform and netsuite."
    drill_fields: [detail*]
  }

  measure: total_abs_diff_platform_minus_netsuite_max_date_lc {
    type: sum
    group_label: "Differences"
    sql: ${abs_diff_platform_minus_netsuite_max_date_lc} ;;
    value_format_name: decimal_2
    description: "Total Absolute Diff LC amount between platform and netsuite."
    drill_fields: [detail*]
  }

  measure: total_not_explained_diff_amount_usd {
    type: sum
    group_label: "Platform"
    sql: ${not_explained_diff_amount_usd} ;;
    value_format_name: decimal_2
    description: "Total Platform amount in USD not explained."
    drill_fields: [detail*]
  }

  measure: total_not_explained_diff_amount_lc {
    type: sum
    group_label: "Platform"
    sql: ${not_explained_diff_amount_lc} ;;
    value_format_name: decimal_2
    description: "Total Platform amount in LC not explained."
    drill_fields: [detail*]
  }

}
