include: "../base/fact_referral_invitations.view.lkml"
view: +fact_referral_invitations {

##################
#------SETS------#
##################

#{

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{
#}

#######################
#  CUSTOM MEASURES  #
#######################

  measure: count_invitations {
    type: count_distinct
    sql: ${referral_invitation_id} ;;
    description: "count unique invitations"
  }

  measure: count_inviters {
    type: count_distinct
    sql: ${inviter_profile_id} ;;
    description: "count unique inviters"
  }

  measure: count_invitees {
    type: count_distinct
    sql: ${invitee_profile_id} ;;
    description: "count unique invitees"
  }

  measure: sum_paid_awards_amount{
    type: sum
    sql: ${total_paid_rewards_amount} ;;
    description: "Total amount rewards that was paid"
  }

  measure: sum_awards_amount{
    type: sum
    sql: ${total_paid_rewards_amount} ;;
    description: "Total amount rewards that can be paid"
  }

  measure: sum_paid_reward_count{
    type: sum
    sql: ${paid_reward_count} ;;
    description: "Number of paid rewards"
  }
}
