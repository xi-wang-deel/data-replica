{% docs revenues_monthly %}
### Context

We capture revenue via three aggregations, the first being on the contract, then the client, and finally the organization level. All of these tables collect data on the monthly level, which provides the capability to store monthly level calculations. Tables for the revenue aggregation match in content description, meaning each tables contains the same field structure.

These tables are utilized to power our vitally traits around ARR, MRR, and revenue. For the account traits, we target the organization table. And for the user traits, we target the client level table. 
* For total revenues over all time, we grab the latest record per organization/client. 
* For ARR, MRR, and revenue comparisons, we do this only for accounts - so we pull the previous months record from the organization level.

### Specific Model
{% enddocs %}
