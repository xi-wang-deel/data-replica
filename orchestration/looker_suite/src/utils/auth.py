import os
import urllib.parse
import browser_cookie3


def get_chrome_cookies(profile_name="Profile 1"):
    """
    Get Chrome cookies for the specified profile.
    Uses waterfall logic only when using the default profile ("Profile 1").
    """
    if profile_name == "Profile 1":
        profiles_to_try = ["Profile 1", "Profile 2", "Default"]
    else:
        profiles_to_try = [profile_name]

    last_exception = None

    for profile in profiles_to_try:
        try:
            profile_path = os.path.expandvars(
                rf"~/Library/Application Support/Google/Chrome/{profile}"
            )
            cookie_file = os.path.join(os.path.expanduser(profile_path), "Cookies")
            return browser_cookie3.chrome(cookie_file=cookie_file)
        except Exception as e:
            last_exception = e
            continue
    raise last_exception


def extract_token(cookies, name, domain_contains=None):
    for cookie in cookies:
        if cookie.name == name and (domain_contains is None or domain_contains in cookie.domain):
            return urllib.parse.unquote(cookie.value)
    return None


def get_looker_tokens(profile_name="Profile 1"):
    """
    Get Looker CSRF token and rack session from Chrome cookies.
    """
    cookies = get_chrome_cookies(profile_name)
    csrf_token = extract_token(cookies, "CSRF-TOKEN", domain_contains="deel.cloud.looker.com")
    rack_session = extract_token(cookies, "rack.session",
                                 domain_contains="deel.cloud.looker.com")
    if not csrf_token or not rack_session:
        raise ValueError("Missing Looker tokens in Chrome cookies.")

    return csrf_token, rack_session
