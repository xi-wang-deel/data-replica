## rpt_reconciliation_metric_snapshot

{% docs rpt_north_star_reconciliation_snapshot__reconciliation_percentage %}
percentage of reconciled transactions (total reconciliations / total transactions)
{% enddocs %}

{% docs rpt_north_star_reconciliation_snapshot__false_positive_percentage %}
percentage of false positives. False positives are transactions that are reconciled with errors (wrong or missing data).
{% enddocs %}

{% docs rpt_north_star_reconciliation_snapshot__balance_percentage %}
Percentage of 'ok balances' / total balances. 
'Ok balances' are balances with (closing balance - opening balance) - (sum incoming transactions - sum outgoing transactions) < 1
{% enddocs %}

{% docs rpt_north_star_reconciliation_snapshot__north_star_metric %}
This is a composite: reconciliation_percentage * false_positive_percentage * balance_percentage
{% enddocs %}

{% docs rpt_north_star_reconciliation_snapshot__date %}
This model snapshots the above fields each day. This date filter will be the date of the snapshot. 1 record per day.
{% enddocs %}
