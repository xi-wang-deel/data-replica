view: fact_g2n_retrieval {
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_g2n_retrieval
   -- if prod -- analytics.payroll.fact_g2n_retrieval
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Payroll team ;;
## Created date: 06/11/25;;
## Updated date: 06/11/25;;
## Description:Temporary table to query G2N retrieval events created after the G2N report has been uploaded to Deel's system in S3.The events includes all vendors (third party and deel software). In the future the source should be replaced by payroll_data_sync_hub.g2n_report_tasks.Docs with more information: https://docs.google.com/document/d/189q7sXNGZUYg9xADdI_s4UmRV22VZpjK4hQCgHgtgcQ/edit?tab=t.0;;

#}

##################
#---DIMENSIONS---#
##################

#{

    dimension: history_log_record_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.history_log_record_id ;;
      description: "Table PK"
      primary_key: yes
      hidden: yes
    }

    dimension: triggered_by_profile_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.triggered_by_profile_id ;;
      description: "Profile ID of the user that triggered the manual event"
    }

    dimension: legal_entity_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.legal_entity_id ;;
      description: "ID of the Legal Entity associated with the record as per the public.LegalEntities table"
    }

    dimension: payroll_tracking_cycles_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.payroll_tracking_cycles_id ;;
      description: "Reference to deel_payroll_control_center.payroll_tracking_cycles table"
    }

    dimension: payroll_event_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.payroll_event_id ;;
      description: "Identification of payroll cycles"
    }


    dimension: source {
      type: string
      group_label: "G2N Retrieval Dimensions"
      sql: ${TABLE}.source ;;
      description: "Source provider of the record. From example, Deel sending data to PaySpace. Deel is the source"
    }

    dimension: target {
      type: string
      group_label: "G2N Retrieval Dimensions"
      sql: ${TABLE}.target ;;
      description: "Target provider of the record. From example, Deel sending data to PaySpace. Payspace is the target"
    }

    dimension: country {
      type: string
      group_label: "G2N Retrieval Dimensions"
      sql: ${TABLE}.country ;;
      description: "Country related to source and target providers. ISO 3166-1 alpha-2 code. FK for common.countries"
    }

    dimension: entity_name {
      type: string
      group_label: "G2N Retrieval Dimensions"
      sql: ${TABLE}.entity_name ;;
      description: "Entity related with the record, a contract, a client, etc."
    }


    dimension: status {
      type: string
      group_label: "G2N Retrieval Dimensions"
      sql: ${TABLE}.status ;;
      description: "Status of the record"
    }

    dimension: sync_mode {
      type: string
      group_label: "G2N Retrieval Dimensions"
      sql: ${TABLE}.sync_mode ;;
      description: "Synchronization mode of the record"
    }

    dimension: experience_type {
      type: string
      group_label: "G2N Retrieval Dimensions"
      sql: ${TABLE}.experience_type ;;
      description: "Identifies the type of experience (GP, EOR and PEO) these settings refer to"
    }

    dimension: payroll_integration {
      type: yesno
      group_label: "G2N Retrieval Dimensions"
      sql: ${TABLE}.payroll_integration ;;
      description: "TRUE if the event was generated through integration"
    }

    dimension_group: created_at {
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
      description: "Timestamp when the record was created"
    }

    dimension_group: updated_at {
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
      sql: ${TABLE}.updated_at ;;
      description: "Timestamp when the record was last updated"
    }

#}

##################
#---MEASURES---#
##################

#{

    measure: count {
      label: "Count G2N retrieval"
      type: count
    }

#}

  }
