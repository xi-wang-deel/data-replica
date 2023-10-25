{% docs deel_public_user_devices__id %}
{% enddocs %}

{% docs deel_public_user_devices__country %}
country of the user device
{% enddocs %}

{% docs deel_public_user_devices__city %}
city of the user device
{% enddocs %}

{% docs deel_public_user_devices__ip %}
ip of the user device
{% enddocs %}

{% docs deel_public_user_devices__latitude %}
latitude of the user device
{% enddocs %}

{% docs deel_public_user_devices__created_at %}
when the record was created
{% enddocs %}

{% docs deel_public_user_devices__type %}
type of the user device
{% enddocs %}

{% docs deel_public_user_devices__updated_at %}
when the record was last updated
{% enddocs %}

{% docs deel_public_user_devices__logged_out_at %}
when the user logouts from a user device, the JWT token must be invalidated, we use this column for it
{% enddocs %}

{% docs deel_public_user_devices__user_id %}
the user_id of the user. Used to join with other tables like dim_user
{% enddocs %}

{% docs deel_public_user_devices__browser %}
the browser of the user device which was used
{% enddocs %}

{% docs deel_public_user_devices__fingerprint %}
is a hash of the userAgent and accept language header, is a way to unique identify that user device
{% enddocs %}

{% docs deel_public_user_devices__trusted_at %}
the date that the device was trusted, this can be renewed, since every 7 days they will need to trust the device again
{% enddocs %}

{% docs deel_public_user_devices__device %}
the actual device, like Apple Macintosh, iPhone, etc.
{% enddocs %}

{% docs deel_public_user_devices__user_agent %}
details regarding the device like exact version of the browser
{% enddocs %}

{% docs deel_public_user_devices__longitude %}
longitude of the device
{% enddocs %}

{% docs deel_public_user_devices__fivetran_deleted %}
fivetran common fields
{% enddocs %}

{% docs deel_public_user_devices__fivetran_synced %}
fivetran common fields
{% enddocs %}