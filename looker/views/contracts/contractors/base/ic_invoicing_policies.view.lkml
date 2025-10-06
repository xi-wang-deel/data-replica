view: ic_invoicing_policies {
  sql_table_name:
   -- if dev -- dev_analytics.contracts.ic_invoicing_policies
   -- if prod -- analytics.contracts.ic_invoicing_policies
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JONNY_DRODGE' ;;
## Created date:03/05/25;;
## Updated date:03/05/25;;
## Description:;; DEV Owner: Alexey Panashchenko, BE Engineer. Model to store work statement payment policies to store payment cycle settings

#}

##################
#---DIMENSIONS---#
##################

#{

    dimension: work_statement_payment_policy_id {
      group_label: "IDs"
      type: number
      primary_key: yes
      sql: ${TABLE}.work_statement_payment_policy_id ;;
      description: "PK of the table"
    }

    dimension: organization_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.organization_id ;;
      description: "Reference to Organizations table"
    }

    dimension: name {
      group_label: "Invoice Policy Info"
      type: string
      sql: ${TABLE}.name ;;
      description: "Work statement policy name"
    }

    dimension: description {
      group_label: "Invoice Policy Info"
      type: string
      sql: ${TABLE}.description ;;
      description: "Work statement policy description"
    }

    dimension: scale {
      group_label: "Invoice Policy Info"
      type: string
      sql: ${TABLE}.scale ;;
      description: "Scale for payment (how often contractor has to be paid)"
    }

    dimension: end_type {
      group_label: "Invoice Policy Info"
      type: string
      sql: ${TABLE}.end_type ;;
      description: "Cycle end can be either 1-7 or 1-31"
    }

    dimension: due_type {
      group_label: "Invoice Policy Info"
      type: string
      sql: ${TABLE}.due_type ;;
      description: "Type of payment due to calculate end value"
    }

    dimension: active_status {
      group_label: "Invoice Policy Info"
      type: string
      sql: ${TABLE}.active_status ;;
      description: "Payment policy active status. Policy can be deleted only if it is not used in any work statement"
    }

    dimension: end_day {
      group_label: "Invoice Policy Info"
      type: number
      sql: ${TABLE}.end_day ;;
      description: "Cycle end can be either 1-31 or 1-7"
    }

    dimension: due_days {
      group_label: "Invoice Policy Info"
      type: number
      sql: ${TABLE}.due_days ;;
      description: "Amount of days(0-90) after cycleEndDay to release money for contractor"
    }

    dimension: semimonthly_first_day {
      group_label: "Invoice Policy Info"
      type: number
      sql: ${TABLE}.semimonthly_first_day ;;
      description: "Day of week(1-7)|month(1-31) for payment depends on cycle scale, used in payment cycles dates calculation"
    }

    dimension: semimonthly_second_day {
      group_label: "Invoice Policy Info"
      type: number
      sql: ${TABLE}.semimonthly_second_day ;;
      description: "Day of month(1-31) for second payment in 'semimonthly' cycle scale used in cycles dates calculation"
    }

    dimension: is_pay_before_weekends {
      group_label: "Invoice Policy Info"
      type: yesno
      sql: ${TABLE}.is_pay_before_weekends ;;
      description: "Explains should we release money before weekends or not"
    }

    dimension_group: created_at {
      group_label: "Invoice Policy Info"
      type: time
      timeframes: [
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.created_at ;;
      description: "Timestamp when the record is created"
    }

    dimension_group: updated_at {
      group_label: "Invoice Policy Info"
      type: time
      timeframes: [
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.updated_at ;;
      description: "Timestamp when the record is updated"
    }

#}

  }
