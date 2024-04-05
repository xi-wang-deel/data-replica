view: shield_contracts {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_shield.shield_contracts
    -- if prod -- analytics.dbt_deel_shield.shield_contracts
    ;;

  dimension: contract_id {
    primary_key: yes
    label: "Contract ID"
    description: "ID of the contract"
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension_group: created {
    group_label: "Creation Date"
    label: "Creation"
    description: "Time when the shield contract was created"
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: ct_work_statements {
    label: "Count Work Statements"
    description: "Count of the work statements linked to the shield contract. >1 work statement indicates that the contract has been amended"
    type: number
    sql: ${TABLE}."CT_WORK_STATEMENTS" ;;
  }

  dimension: deleted_at {
    group_label: "Deletion Date"
    label: "Deletion"
    description: "Time when the shield contract was deleted"
    type: string
    sql: ${TABLE}."DELETED_AT" ;;
  }

  dimension: hours_deel_signs_after_last_party {
    label: "Hours Deel Signs After Last Party Signed"
    description: "Count of hours that took Deel to sign after the last party signed (i.e. contractor or client). Note that it can be negative in some cases (e.g. the contractor signs after Deel)"
    type: number
    sql: ${TABLE}."HOURS_DEEL_SIGNS_AFTER_LAST_PARTY" ;;
  }

  dimension: is_deposit_required {
    label: "Is Deposit Required"
    description: "Boolean to indicate if the deposit for shield is required"
    type: yesno
    sql: ${TABLE}."IS_DEPOSIT_REQUIRED" ;;
  }

  dimension: is_shield_deposit_required_before_sign {
    label: "Is Shield Deposit Required Before Sign"
    description: "Boolean to indicate if the deposit for shield is required before signing"
    type: yesno
    sql: ${TABLE}."IS_SHIELD_DEPOSIT_REQUIRED_BEFORE_SIGN" ;;
  }

  dimension: latest_client_signature {
    label: "Latest Client Signature"
    description: "Latest signature from the client. If the shield contract was amended, this field will include the client's signature from the amendement"
    type: string
    sql: ${TABLE}."LATEST_CLIENT_SIGNATURE" ;;
  }

  dimension_group: latest_client_signed {
    group_label: "Latest Client Signature Date"
    label: "Latest Client Signature"
    description: "Time of the latest signature from the client. If the shield contract was amended, this field will include the time when the client signed the amendement"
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
    sql: CAST(${TABLE}."LATEST_CLIENT_SIGNED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: latest_contractor_signature {
    label: "Latest Contractor Signature"
    description: "Latest signature from the contractor. If the shield contract was amended, this field will include the contractor's signature from the amendement"
    type: string
    sql: ${TABLE}."LATEST_CONTRACTOR_SIGNATURE" ;;
  }

  dimension_group: latest_contractor_signed {
    group_label: "Latest Contractor Signature Date"
    label: "Latest Contractor Signature"
    description: "Time of the latest signature from the contractor. If the shield contract was amended, this field will include the time when the contractor signed the amendement"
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
    sql: CAST(${TABLE}."LATEST_CONTRACTOR_SIGNED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: latest_deel_signature {
    label: "Latest Deel Signature"
    description: "Latest signature from Deel. If the shield contract was amended, this field will include Deel's signature from the amendement"
    type: string
    sql: ${TABLE}."LATEST_DEEL_SIGNATURE" ;;
  }

  dimension_group: latest_deel_signed {
    group_label: "Latest Deel Signature Date"
    label: "Latest Deel Signature"
    description: "Time of the latest signature from Deel. If the shield contract was amended, this field will include the time when Deel signed the amendement"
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
    sql: CAST(${TABLE}."LATEST_DEEL_SIGNED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: shield_agreement_datum_id {
    label: "Shield Agreement Datum ID"
    description: "Reference to the shield agreement table"
    type: number
    sql: ${TABLE}."SHIELD_AGREEMENT_DATUM_ID" ;;
  }

  dimension_group: updated {
    group_label: "Update Date"
    label: "Update"
    description: "Time when the shield contract was updated"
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  measure: count {
    label: "Count Shield Contracts"
    type: count
    drill_fields: [contract_id, created_raw, latest_client_signed_raw, latest_contractor_signed_raw, latest_deel_signed_raw]
  }

  measure: average {
    label: "Average Hours Deel Signs After Last Party Signed"
    type: average
    drill_fields: [contract_id, created_raw, latest_client_signed_raw, latest_contractor_signed_raw, latest_deel_signed_raw, hours_deel_signs_after_last_party]
    sql: ${hours_deel_signs_after_last_party} ;;
    value_format: "0.00"
  }

  measure: median {
    label: "Median Hours Deel Signs After Last Party Signed"
    type: median
    drill_fields: [contract_id, created_raw, latest_client_signed_raw, latest_contractor_signed_raw, latest_deel_signed_raw, hours_deel_signs_after_last_party]
    sql: ${hours_deel_signs_after_last_party} ;;
    value_format: "0.00"
  }

  parameter: created_at_parameter {
    type: unquoted
    allowed_value: {
      label: "Break down by Month"
      value: "month"
    }
    allowed_value: {
      label: "Break down by Week"
      value: "week"
    }
    allowed_value: {
      label: "Break down by Day"
      value: "day"
    }
  }

  dimension: created_at_dynamic {
    sql:
    {% if created_at_parameter._parameter_value == 'month' %}
      ${created_month}
    {% elsif created_at_parameter._parameter_value == 'week' %}
      ${created_week}
    {% elsif created_at_parameter._parameter_value == 'day' %}
      ${created_date}
    {% else %}
      ${created_date}
    {% endif %};;
  }
}
