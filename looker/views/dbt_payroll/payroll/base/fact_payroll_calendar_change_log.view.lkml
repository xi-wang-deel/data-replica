view: fact_payroll_calendar_change_log {
  label: "fact_payroll_calendar_change_log"
  sql_table_name:
   -- if dev -- dev_analytics.dbt_payroll.fact_payroll_calendar_change_log
   -- if prod -- analytics.dbt_payroll.fact_payroll_calendar_change_log
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 09/17/24;;
## Updated date: 09/17/24;;
## Description: View model with payroll calendar change log data

#}

##################
#------SETS------#
##################

#{

    set: detail {
      fields: [
        payroll_settings_id,
        payroll_legal_entity_id,
        experience_type,
        has_embedded_payroll_enabled,
        is_soft_gp_enabled,
        is_payroll_entity_setting_active,
        calendar_uploaded_raw,
        uploader_email
      ]
    }

#}

##################
#---DIMENSIONS---#
##################

#{

    dimension: payroll_calendar_change_log_id {
      type: string
      primary_key: yes
      group_label: "IDs"
      sql: ${TABLE}.payroll_calendar_change_log_id ;;
      description: "ID of the payroll change log record"
    }

    dimension: payroll_settings_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.payroll_settings_id ;;
      description: "ID of payroll setting"
    }

    dimension: uploader_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.uploader_id ;;
      description: "It is the ID of user that uploaded the payroll calendar version"
    }

    dimension: payroll_legal_entity_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.payroll_legal_entity_id ;;
      description: "ID of legal entity"
    }

    dimension: tax_year {
      type: string
      group_label: "Calendar fields"
      sql: ${TABLE}.tax_year ;;
      description: "Tax year of the payroll calendar uploaded"
    }

    dimension: experience_type {
      type: string
      group_label: "Calendar fields"
      sql: ${TABLE}.experience_type ;;
      description: "Identifies the type of experience (GP or EOR) these settings refer to"
    }

    dimension: payroll_settings_name {
      type: string
      group_label: "Calendar fields"
      sql: ${TABLE}.payroll_settings_name ;;
      description: "Name of the payroll settings. It is the same as the name of payroll group"
    }

    dimension: uploader_email {
      type: string
      group_label: "Calendar fields"
      sql: ${TABLE}.uploader_email ;;
      description: "Email of the user who uploaded the payroll calendar"
    }

    dimension: has_embedded_payroll_enabled {
      type: yesno
      group_label: "Flags"
      sql: ${TABLE}.has_embedded_payroll_enabled ;;
      description: "Boolean flag to identify if the payroll setting has embedded payroll enabled.
      Embedded payroll is an internal term for US Payroll.
      More information: https://wiki.deel.network/en/internal/pkb/Embedded-payroll/us-embedded-payroll"
    }

    dimension: is_soft_gp_enabled {
      type: yesno
      group_label: "Flags"
      sql: ${TABLE}.is_soft_gp_enabled ;;
      description: "Indicates that an entity payroll is processed by a third party"
    }

    dimension: is_payroll_entity_setting_active {
      type: yesno
      group_label: "Flags"
      sql: ${TABLE}.is_payroll_entity_setting_active ;;
      description: "Indicates is payroll settings active or not"
    }

    dimension_group: calendar_uploaded {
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
      sql: ${TABLE}.calendar_uploaded_at ;;
      description: "Timestamp of when the payroll calendar was uploaded "
    }

#}

##################
#----MEASURES----#
##################

#{

    measure: count {
      label: "# payroll calendar change"
      description: "Count of all payroll calendar change"
      type: count
      drill_fields: [detail*]
    }

    measure: count_entity_calendar_change {
      label: "# entity calendar change"
      description: "Count of entities with at least one payroll calendar change"
      type: count_distinct
      sql: ${payroll_legal_entity_id} ;;
      drill_fields: [detail*]
    }

#}

  }
