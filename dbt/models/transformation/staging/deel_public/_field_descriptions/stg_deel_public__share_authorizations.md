# stg_deel_public__share_authorizations

{% docs stg_deel_public__share_authorizations__share_authorization_id %}
Primary Key.
{% enddocs %}

{% docs stg_deel_public__share_authorizations__resource_id %}
The ID of the resource to share, the referenced data structure is defined by the resource_type, since it's a polymorphic relation no database foreign keys are enforced.
{% enddocs %}

{% docs stg_deel_public__share_authorizations__created_by_profile_id %}
The profile ID of the user who shared the resource.
{% enddocs %}

{% docs stg_deel_public__share_authorizations__oid %}
Encoded id of the record.
{% enddocs %}

{% docs stg_deel_public__share_authorizations__resource_type %}
The resource type, supports any custom type which makes the authorization reusable for any deel resource that needs to be shared with guests.
{% enddocs %}

{% docs stg_deel_public__share_authorizations__is_revoked %}
Boolean to indicate if this token access was revoked or not by the user who shared the resource.
{% enddocs %}

{% docs stg_deel_public__share_authorizations__created_at %}
Timestamp when the share authorization record was created
{% enddocs %}

{% docs stg_deel_public__share_authorizations__updated_at %}
Timestamp when the share authorization record was last updated
{% enddocs %}

{% docs stg_deel_public__share_authorizations__expired_at %}
The date when the access token expires, usually is never null however the expired at is set after the share access is created because the share authorization ID is needed to generate the authorization token.
{% enddocs %}

{% docs stg_deel_public__share_authorizations__revoked_at %}
The date when the access token was revoked.
{% enddocs %}