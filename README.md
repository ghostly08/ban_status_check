# README

# User Ban Management API

A **Rails API** that enforces user bans based on:
- **Country whitelisting** (via Cloudflare `CF-IPCountry` header).
- **Tor/VPN detection** (via [VPNAPI](https://vpnapi.io/)).
- **Rooted device detection** (via client parameters).
- **Integrity logging** (PostgreSQL) for audit trails.

---

## 🚀 Features
   Feature               | Description                                                                                     |
 |-----------------------|-------------------------------------------------------------------------------------------------|
 | **Country Whitelisting** | Bans users if their country (from `CF-IPCountry` header) is not in a Redis whitelist.          |
 | **Tor/VPN Detection**  | Uses VPNAPI to check if an IP is a Tor exit node or VPN. Results are cached in Redis for 24 hours. |
 | **Rooted Device Check** | Bans users if `rooted_device: true` is sent in the request.                                    |
 | **Integrity Logging**  | Logs user creation, ban status changes, IP, country, rooted device, proxy, and VPN status.      |
 | **Redis Caching**      | Caches VPNAPI responses and country whitelists for performance.                              |

---

## 🛠️ Tech Stack

- **Backend**: Ruby on Rails (API-only)
- **Database**: PostgreSQL
- **Caching**: Redis
- **HTTP Client**: Faraday (for VPNAPI calls)
- **Testing**: RSpec, Webmock

---

## 📦 Setup

### Prerequisites
- Ruby **3.2+**
- Rails **8.0+**
- PostgreSQL **18+**
- Redis

### Redis white listed countries:
"US", "CA", "GB", "ES", "FR", "IT", "AL"

### trusted_proxies:
See `config/initializers/trusted_proxies.rb`
