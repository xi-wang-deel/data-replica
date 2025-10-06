view: fact_treasury_reconciliations {
  sql_table_name:
    -- if dev -- dev_analytics.treasury.fact_treasury_reconciliations
    -- if prod -- analytics.treasury.fact_treasury_reconciliations
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:12/11/23;;
## Updated date:12/11/23;;
## Description:'Table with tag associated to each TMS reconciliation transaction';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: reconciliation_id {
    type: string
    primary_key: yes
    group_label: " IDs"
    sql: ${TABLE}.reconciliation_id ;;
    link: {
      label: "TMS Link"
      url: "https://treasury.deel.network/admin/resources/reconciliations/records/{{ value }}/newUiShow"
    }
    description: "PK"
  }

  dimension: external_financial_account_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.external_financial_account_id ;;
    description: "Unique identifier for the Financial Account"
  }

  dimension: receiver_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.receiver_id ;;
    description: "Unique identifier for the Receiver"
  }

  dimension: deel_platform_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.deel_platform_id ;;
    description: "Unique identifier to link to an admin event"
  }

  dimension: netsuite_journal_entry_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.netsuite_journal_entry_id ;;
    link: {
      label: "Netsuite Link"
      url: "https://7247378.app.netsuite.com/app/accounting/transactions/journal.nl?id={{ value }}&whence="
    }

    description: "Unique identifier to link to an Netsuite Migration ID"
  }

  dimension: reconciled_by {
    type: string
    sql: ${TABLE}.reconciled_by ;;
    description: ""
  }

  dimension: explanation {
    type: string
    sql: ${TABLE}.explanation ;;
    description: "Describes the transaction"
  }

  dimension: reconciliation_method {
    type: string
    sql: ${TABLE}.reconciliation_method ;;
    description: "Describes the method of the reconciliation:
                    1. Attachment: automatic by the system with attachment
                    2. Internal: automatic by the system could have attachment or not
                    3. Explanation: manual reconciliation"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "Describes the transaction Type:
            1.Failed
            2.Inter-Account
            3.Inter-Company
            4.Returned
            5.Third Party
            6.ThirdParty
            7.Transaction Fee
            8.Undefined"
  }

  dimension: deel_platform_type {
    type: string
    sql: ${TABLE}.deel_platform_type ;;
    description: "Describes the admin event type"
  }

  dimension: attachment_counter_party_amount {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.attachment_counter_party_amount ;;
    description: "Shows the counter party amount displayed in the document attached"
  }

  dimension: attachment_counter_party_currency {
    type: string
    sql: ${TABLE}.attachment_counter_party_currency ;;
    description: "Shows the counter party currency displayed in the document attached"
  }

  dimension: attachment_amount {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.attachment_amount ;;
    description: "Shows the amount displayed in the document attached"
  }

  dimension: attachment_fx_rate {
    type: number
    value_format_name: decimal_3
    sql: ${TABLE}.attachment_fx_rate ;;
    description: "Shows the fx rate displayed in the document attached"
  }

  dimension: attachment_currency {
    type: string
    sql: ${TABLE}.attachment_currency ;;
    description: "Shows the counter party currency displayed in the document attached"
  }

  dimension: is_reconciled {
    type: yesno
    sql: ${TABLE}.is_reconciled ;;
    description: "Flags if the Reconciliation is True/False"
  }

  dimension: is_reconciliation_modified_after_migration {
    type: yesno
    sql: ${TABLE}.is_reconciliation_modified_after_migration ;;
    description: "Indicates if the reconciliation has been changed after the migration"
  }

  dimension: hours_migration_to_change {
    type: number
    sql: ${TABLE}.hours_migration_to_change ;;
    description: "Number of hours between the migration date and the change date of the reconciliation"
  }

  dimension_group: created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Timestamp for financial account creation"
  }

  dimension_group: netsuite_transaction_created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.netsuite_transaction_created_at ;;
    description: "Netsuite transaction creation timestamp"
  }

  dimension_group: last_change_recorded {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_change_recorded_at ;;
    description: "Timestamp for the last change recorded in the reconciliation"
  }

#}

##################
#----MEASURES----#
##################

#{

#}

}
