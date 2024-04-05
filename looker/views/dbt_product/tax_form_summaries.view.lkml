view: tax_form_summaries {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.tax_form_summaries
    -- if prod -- analytics.dbt_product.tax_form_summaries
    ;;

  drill_fields: [tax_form_summary_id]

  dimension: tax_form_summary_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."TAX_FORM_SUMMARY_ID" ;;
  }

  dimension: contractor_id {
    type: number
    sql: ${TABLE}."CONTRACTOR_ID" ;;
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: extra_amount_usd {
    type: number
    sql: ${TABLE}."EXTRA_AMOUNT_USD" ;;
  }

  dimension: is_1099_required {
    type: yesno
    sql: ${TABLE}."IS_1099_REQUIRED" ;;
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}."LEGAL_ENTITY_ID" ;;
  }

  dimension: required_tax_form {
    type: string
    sql: ${TABLE}."REQUIRED_TAX_FORM" ;;
  }

  dimension_group: updated {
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

  dimension: year {
    type: number
    sql: ${TABLE}."YEAR" ;;
  }

  dimension: yearly_tax_amount_usd {
    type: number
    sql: ${TABLE}."YEARLY_TAX_AMOUNT_USD" ;;
  }

  dimension: tax_form_missing_or_incorrect {
    type: yesno
    sql: case when ${tax_forms.tax_form_id} is null or (${tax_forms.tax_form_type} <> ${required_tax_form}) then true else false end ;;
  }

  dimension: tax_form_missing {
    type: yesno
    sql: case when ${tax_forms.tax_form_id} is null then true else false end ;;
  }

  dimension: tax_form_incorrect {
    type: yesno
    sql: case when ${tax_forms.tax_form_type} <> ${required_tax_form} then true else false end ;;
  }

  dimension: has_any_paid_invoice {
    type: yesno
    sql: case when ${yearly_tax_amount_usd} > 0 or ${extra_amount_usd} > 0 then true else false end ;;
  }

  dimension: total_paid_invoice_amount {
    type: number
    sql:  ${yearly_tax_amount_usd} + ${extra_amount_usd}  ;;
  }

  dimension: status {
    type: string
    description: "Status of tax form, NONEXISTING if was not filled at all, EXPIRED existing form is not updated to current year, SUBMITTED created or updated to current year"
    sql:  ${TABLE}."STATUS";;
  }

  dimension: is_shielded {
    type: yesno
    description: "Flags if if any of contracts under tax form is shielded"
    sql:  ${TABLE}."IS_SHIELDED";;
  }


##### MEASURES #####


  measure: count {
    type: count
    drill_fields: [tax_form_summary_id]
  }

  measure: eligible_contractors {
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: ${contractor_id} ;;
  }

##### W9 Funnel Metrics

##### CONTRACTS
  measure: count_eligible_w9_forms{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${required_tax_form} = 'W9' then ${tax_form_summary_id} end ;;
  }

  measure: count_filed_w9_forms{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${required_tax_form} = 'W9' and ${tax_form_missing_or_incorrect} = 'no' then ${tax_form_summary_id} end ;;
  }

  measure: count_w9_forms_with_paid_invoice{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${required_tax_form} = 'W9'  and ${has_any_paid_invoice} = 'yes' then ${tax_form_summary_id} end ;;
  }


##### Contractors

  measure: count_eligible_w9_forms_contractors{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${required_tax_form} = 'W9' then ${contractor_id} end ;;
  }

  measure: count_filed_w9_forms_contractors{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${required_tax_form} = 'W9' and ${tax_form_missing_or_incorrect} = 'no' then ${contractor_id} end ;;
  }

  measure: count_w9_forms_with_paid_invoice_contractors{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${required_tax_form} = 'W9'  and ${has_any_paid_invoice} = 'yes' then ${contractor_id} end ;;
  }

##### W8 Funnel Metrics

##### CONTRACTS
  measure: count_eligible_w8_forms{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${required_tax_form} IN ('W-8BEN','W-8BEN-E') then ${tax_form_summary_id} end ;;
  }

  measure: count_filed_w8_forms{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${required_tax_form} IN ('W-8BEN','W-8BEN-E') and ${tax_form_missing_or_incorrect} = 'no' then ${tax_form_summary_id} end ;;
  }

  measure: count_filed_w8ben_forms{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${required_tax_form} = 'W-8BEN' and ${tax_form_missing_or_incorrect} = 'no' then ${tax_form_summary_id} end ;;
  }

  measure: count_filed_w8bene_forms{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${required_tax_form} = 'W-8BEN-E' and ${tax_form_missing_or_incorrect} = 'no' then ${tax_form_summary_id} end ;;
  }

  measure: count_w8_forms_with_paid_invoice{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${required_tax_form} IN ('W-8BEN','W-8BEN-E')  and ${has_any_paid_invoice} = 'yes' then ${tax_form_summary_id} end ;;
  }


##### Contractors

  measure: count_eligible_w8_forms_contractors{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${required_tax_form} IN ('W-8BEN','W-8BEN-E') then ${contractor_id} end ;;
  }

  measure: count_filed_w8_forms_contractors{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${required_tax_form} IN ('W-8BEN','W-8BEN-E') and ${tax_form_missing_or_incorrect} = 'no' then ${contractor_id} end ;;
  }

  measure: count_w8_forms_with_paid_invoice_contractors{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${required_tax_form} IN ('W-8BEN','W-8BEN-E')  and ${has_any_paid_invoice} = 'yes' then ${contractor_id} end ;;
  }


##### Legal Entities


  measure: count_legal_entities{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: ${legal_entity_id} ;;
  }

  measure: count_missing_taxforms_contractors{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${tax_form_missing_or_incorrect} = 'Yes' and ${required_tax_form} = 'W9' then ${contractor_id} end ;;
  }

  measure: count_missing_W8_taxforms_contractors{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${tax_form_missing_or_incorrect} = 'Yes' and ${required_tax_form} = 'W9' then ${contractor_id} end ;;
  }

##### 1099 TaxForm Metrics

#### Contractor funnel

  measure: count_1099_required{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${is_1099_required} = 'Yes' then ${contractor_id} end ;;
  }

  measure: count_1099_required_and_submitted{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${is_1099_required} = 'Yes' and ${tax_form_1099.tax_form_status} = 'SUBMITTED' then ${contractor_id} end ;;
  }

  measure: count_1099_required_but_missing{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${is_1099_required} = 'Yes' and (${tax_form_1099.tax_form_status} <> 'SUBMITTED' or ${tax_form_1099.tax_form_status} is null) then ${contractor_id} end ;;
  }

#### Contracts funnel

  measure: count_1099_required_contracts{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${is_1099_required} = 'Yes' then ${tax_form_summary_id} end ;;
  }

  measure: count_1099_required_and_submitted_contracts{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${is_1099_required} = 'Yes' and ${tax_form_1099.tax_form_status} = 'SUBMITTED' then ${tax_form_summary_id} end ;;
  }

  measure: count_1099_required_but_missing_contracts{
    type: count_distinct
    drill_fields: [tax_form_summary_id]
    sql: case when ${is_1099_required} = 'Yes' and (${tax_form_1099.tax_form_status} <> 'SUBMITTED' or ${tax_form_1099.tax_form_status} is null) then ${tax_form_summary_id} end ;;
  }

}
