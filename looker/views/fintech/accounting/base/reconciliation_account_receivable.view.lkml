view: reconciliation_account_receivable {
  sql_table_name:
   -- if dev -- dev_analytics.accounting.reconciliation_account_receivable
   -- if prod -- analytics.accounting.reconciliation_account_receivable
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:02/01/25;;
## Updated date:02/01/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

    dimension: unique_key {
      type: string
      primary_key: yes
      group_label: "IDs"
      sql: ${TABLE}.unique_key ;;
      description: "Unique key"
    }

    dimension: invoice_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.invoice_id ;;
      description: "Adjusted invoice id from int_netsuite_invoice_mapping model. Can be filled with other value than invoice ID."
    }

    dimension: netsuite_invoice_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.netsuite_invoice_id ;;
      description: "Adjusted invoice id from int_netsuite_invoice_mapping model. Can be filled with other value than invoice ID."
    }

    dimension: netsuite_array_journal_entry_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.netsuite_array_journal_entry_id ;;
      description: "Array of journal entries from netsuite."
    }

    dimension: netsuite_invoice_type {
      type: string
      group_label: "Netsuite - Transaction attributes"
      sql: ${TABLE}.netsuite_invoice_type ;;
      description: "Invoice type from int_netsuite_invoice_mapping. Can be one of: child, parent, unknown."
    }

    dimension: netsuite_fx_reevaluation_unique_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.netsuite_fx_reevaluation_unique_id ;;
      description: "FX Reevaluation id"
    }

    dimension: netsuite_fx_reevaluation_usd_amount {
      type: number
      group_label: "Netsuite - Transaction attributes"
      sql: ${TABLE}.netsuite_fx_reevaluation_usd_amount ;;
      description: "FX revaluation amount in usd"
    }

    dimension: invoice_id_source {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.invoice_id_source ;;
      description: "Source of the invoice, one off: platform_and_ns, ns_only, platform_only, both_null."
    }

    dimension: contract_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.contract_id ;;
      description: "Contract ID"
    }

    dimension: organization_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.organization_id ;;
      description: "Organization ID"
    }

    dimension: sender_legal_entity_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.sender_legal_entity_id ;;
      description: "Sender legal entity ID"
    }

    dimension: sender_organization_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.sender_organization_id ;;
      description: "Sender organization ID"
    }

    dimension: recipient_legal_entity_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.recipient_legal_entity_id ;;
      description: "Recipient legal entity ID"
    }

    dimension: shield_child_invoice_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.shield_child_invoice_id ;;
      description: "Shield invoice id between the client and Deel linked to the child invoice"
    }

    dimension: status {
      type: string
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.status ;;
      description: "Invoice status"
    }

    dimension: currency {
      type: string
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.currency ;;
      description: "Invoice currency"
    }

    dimension: invoice_type {
      type: string
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.invoice_type ;;
      description: "Invoice type"
    }

    dimension: payment_method {
      type: string
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.payment_method ;;
      description: "Payment method"
    }

    dimension: contract_type {
      type: string
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.contract_type ;;
      description: "Contract type"
    }

    dimension: contract_type_main {
      type: string
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.contract_type_main ;;
      description: "Contract type main"
    }

    dimension: parent_fintech_client_payment_invoice_type {
      type: string
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.parent_fintech_client_payment_invoice_type ;;
      description: "Parent Fintech client payment invoice type"
    }

    dimension: adjusted_parent_fintech_client_payment_invoice_type {
      type: string
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.adjusted_parent_fintech_client_payment_invoice_type ;;
      description: "Adjusted Parent Fintech client payment invoice type"
    }

    dimension: contract_owning_legal_entity_country {
      type: string
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.contract_owning_legal_entity_country ;;
      description: "Contract owning legal entity country"
    }

    dimension: contract_name {
      type: string
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.contract_name ;;
      description: "Contract name"
    }

    dimension: organization_name {
      type: string
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.organization_name ;;
      description: "Organization name"
    }

    dimension: legal_company_name_clean {
      type: string
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.legal_company_name_clean ;;
      description: "Legal company name clean"
    }

    dimension: sender_legal_entity_name {
      type: string
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.sender_legal_entity_name ;;
      description: "Sender legal entity name"
    }

    dimension: recipient_legal_entity_name {
      type: string
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.recipient_legal_entity_name ;;
      description: "Recipient legal entity name"
    }

    dimension: parent_deel_organization_type {
      type: string
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.parent_deel_organization_type ;;
      description: "Deel organization type from parent invoice"
    }

    dimension: parent_status {
      type: string
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.parent_status ;;
      description: "Invoice status from parent invoice."
    }

    dimension: parent_fintech_invoice_payment_status {
      type: string
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.parent_fintech_invoice_payment_status ;;
      description: "Fintech invoice payment status from parent invoice"
    }

    dimension: adjusted_parent_deel_organization_type {
      type: string
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.adjusted_parent_deel_organization_type ;;
      description: "Deel organization type from adjusted parent invoice"
    }

    dimension: adjusted_parent_status {
      type: string
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.adjusted_parent_status ;;
      description: "Invoice status from adjusted parent invoice."
    }

    dimension: adjusted_parent_fintech_invoice_payment_status {
      type: string
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.adjusted_parent_fintech_invoice_payment_status ;;
      description: "Fintech invoice payment status from adjusted parent invoice"
    }

    dimension: platform_amount_usd {
      type: number
      group_label: "Amounts"
      sql: ${TABLE}.platform_amount_usd ;;
      description: "Invoice amount in USD"
    }

    dimension: platform_amount_lc {
      type: number
      group_label: "Amounts"
      sql: ${TABLE}.platform_amount_lc ;;
      description: "Invoice amount in LC"
    }

    dimension: is_written_off {
      type: yesno
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.is_written_off ;;
      description: "Indicates if the invoice has been written off."
    }

    dimension: is_shield_invoice {
      type: yesno
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.is_shield_invoice ;;
      description: "Flags whether the invoice is a shield invoice."
    }

    dimension: parent_fintech_is_payment_with_client_balance {
      type: yesno
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.parent_fintech_is_payment_with_client_balance ;;
      description: "Parent fintech is payment with client balance boolean."
    }

    dimension: adjusted_parent_fintech_is_payment_with_client_balance {
      type: yesno
      group_label: "Platform - Invoice attributes"
      sql: ${TABLE}.adjusted_parent_fintech_is_payment_with_client_balance ;;
      description: "Adjusted parent fintech is payment with client balance boolean."
    }

    dimension_group: issued {
      type: time
      group_label: "Platform - Invoice timestamps"
      timeframes: [
          raw,
          time,
          date,
          week,
          month,
          quarter,
          year
      ]
      sql: ${TABLE}.issued_at ;;
      description: "Issuance timestamp"
    }

    dimension_group: due {
      type: time
      group_label: "Platform - Invoice timestamps"
      timeframes: [
          date,
          week,
          month,
          quarter,
          year
      ]
      sql: ${TABLE}.due_date ;;
      description: "Invoice due date"
    }

    dimension_group: parent_due {
      type: time
      group_label: "Platform - Invoice timestamps"
      timeframes: [
          date,
          week,
          month,
          quarter,
          year
      ]
      sql: ${TABLE}.parent_due_date ;;
      description: "Invoice due date from parent"
    }

    dimension_group: paid {
      type: time
      group_label: "Platform - Invoice timestamps"
      timeframes: [
          raw,
          time,
          date,
          week,
          month,
          quarter,
          year
      ]
      sql: ${TABLE}.paid_at ;;
      description: "Payment timestamp from child"
    }

    dimension_group: updated {
      type: time
      group_label: "Platform - Invoice timestamps"
      timeframes: [
          raw,
          time,
          date,
          week,
          month,
          quarter,
          year
      ]
      sql: ${TABLE}.updated_at ;;
      description: "Updated timestamp"
    }

    dimension_group: parent_transaction_created {
      type: time
      group_label: "Platform - Invoice timestamps"
      timeframes: [
          raw,
          time,
          date,
          week,
          month,
          quarter,
          year
      ]
      sql: ${TABLE}.parent_transaction_created_at ;;
      description: "Transaction creation time in TMS from parent invoice"
    }

    dimension_group: parent_paid {
      type: time
      group_label: "Platform - Invoice timestamps"
      timeframes: [
          raw,
          time,
          date,
          week,
          month,
          quarter,
          year
      ]
      sql: ${TABLE}.parent_paid_at ;;
      description: "Payment timestamp from parent"
    }

    dimension_group: adjusted_parent_transaction_created {
      type: time
      group_label: "Platform - Invoice timestamps"
      timeframes: [
          raw,
          time,
          date,
          week,
          month,
          quarter,
          year
      ]
      sql: ${TABLE}.adjusted_parent_transaction_created_at ;;
      description: "Transaction creation time in TMS from adjusted parent invoice"
    }

    dimension_group: adjusted_parent_paid {
      type: time
      group_label: "Platform - Invoice timestamps"
      timeframes: [
          raw,
          time,
          date,
          week,
          month,
          quarter,
          year
      ]
      sql: ${TABLE}.adjusted_parent_paid_at ;;
      description: "Payment timestamp from adjusted parent"
    }


    dimension_group: netsuite_fx_reevaluation_transaction {
      type: time
      group_label: "Netsuite - Transaction attributes"
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.netsuite_fx_reevaluation_transaction_date ;;
      description: "FX revaluation transaction date"
    }

    dimension_group: netsuite_fx_reevaluation_reversal {
      type: time
      group_label: "Netsuite - Transaction attributes"
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.netsuite_fx_reevaluation_reversal_date ;;
      description: "FX revaluation reversal date"
    }

    dimension_group: netsuite_fx_reevaluation_posting {
      type: time
      group_label: "Netsuite - Transaction attributes"
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.netsuite_fx_reevaluation_posting_date ;;
      description: "FX revaluation posting date"
    }

    dimension_group: dbt_valid_from {
      type: time
      timeframes: [
        raw,
        time,
        date
      ]
      sql: ${TABLE}.dbt_valid_from ;;
      group_label: "Snapshot Timestamps"
      description: "First date from which this record is valid from in the snapshots"
   }

    dimension_group: dbt_valid_to {
      type: time
      timeframes: [
        raw,
        time,
        date
      ]
      sql: ${TABLE}.dbt_valid_to ;;
      group_label: "Snapshot Timestamps"
      description: "First date from which this record is valid until in the snapshots. If null, still valid"
    }


    dimension_group: dbt_updated {
      type: time
      timeframes: [
        raw,
        time,
        date
      ]
      sql: ${TABLE}.dbt_updated_at ;;
      group_label: "Snapshot Timestamps"
      description: "Time at which the record was updated in the snapshots"
    }

    dimension: report_type {
      type: string
      sql: ${TABLE}.report_type ;;
      group_label: "Snapshot"
      description: "Indicates if the data is coming from snapshot or live."
    }
}
