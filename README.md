# 🎨 Art Gallery & Auction House — REST API Backend

> Node.js + Express backend for the Oracle SQL project  
> Aryan Thakkar | Tulika Jain | Vanshaj Sharma — UCS310 DBMS, Thapar Institute

---

## Tech Stack
| Layer | Technology |
|---|---|
| Runtime | Node.js 18+ |
| Framework | Express 4 |
| Database | Oracle (via `oracledb` v6 thin mode) |
| Extras | dotenv, cors, morgan |

---

## Setup

### 1. Install dependencies
```bash
npm install
```

### 2. Configure environment
```bash
cp .env.example .env
# Edit .env with your Oracle credentials
```

**.env**
```
DB_USER=your_username
DB_PASSWORD=your_password
DB_CONNECTION_STRING=localhost:1521/XEPDB1
PORT=3000
```

### 3. Run the server
```bash
# Production
npm start

# Development (auto-restart on file changes)
npm run dev
```

---

## API Reference

### 🏥 Health
| Method | Endpoint | Description |
|---|---|---|
| GET | `/health` | Server health check |

---

### 🎭 Artists  `/api/artists`
| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/artists` | List all artists |
| GET | `/api/artists/:id` | Get artist by ID |
| GET | `/api/artists/:id/artworks` | All artworks by artist |
| GET | `/api/artists/:id/stats` | Artwork count (uses `fn_get_artist_artwork_count`) |
| POST | `/api/artists` | Add artist (calls `proc_add_artist`) |
| PUT | `/api/artists/:id` | Update artist |
| DELETE | `/api/artists/:id` | Delete artist |

**POST /api/artists body:**
```json
{ "name": "Subodh Gupta", "country": "India", "birth_year": 1964 }
```

---

### 🖼️ Artworks  `/api/artworks`
| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/artworks` | List all artworks (filters: `?type=&category_id=&min_price=&max_price=&artist_id=`) |
| GET | `/api/artworks/:id` | Get artwork by ID |
| GET | `/api/artworks/:id/ownership-history` | Ownership chain for artwork |
| POST | `/api/artworks` | Add artwork (calls `proc_add_artwork`) |
| PUT | `/api/artworks/:id` | Update artwork |
| DELETE | `/api/artworks/:id` | Delete artwork |

**POST /api/artworks body:**
```json
{ "title": "Steel Buckets", "year_created": 2000, "type": "Sculpture",
  "base_price": 2000000, "artist_id": 21, "category_id": 2 }
```

---

### 🔨 Auctions  `/api/auctions`
| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/auctions` | All auctions (`?status=Active\|Closed`) |
| GET | `/api/auctions/active` | Active auctions (uses `vw_active_auctions`) |
| GET | `/api/auctions/results` | Auction results (uses `vw_auction_results`) |
| GET | `/api/auctions/:id` | Auction details |
| GET | `/api/auctions/:id/items` | Items in auction with current highest bid |
| POST | `/api/auctions` | Create new auction |
| POST | `/api/auctions/:id/close` | Close auction (calls `proc_close_auction`) |
| POST | `/api/auctions/:id/items` | Add artwork to auction |

**POST /api/auctions body:**
```json
{ "start_date": "2024-03-01", "end_date": "2024-03-15", "staff_id": 3 }
```

---

### 💰 Bids  `/api/bids`
| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/bids/item/:auction_item_id` | All bids for an auction item |
| GET | `/api/bids/item/:auction_item_id/highest` | Highest bid (uses `fn_get_highest_bid`) |
| GET | `/api/bids/buyer/:buyer_id` | All bids by a buyer |
| POST | `/api/bids` | Place a bid (calls `proc_place_bid`) |

**POST /api/bids body:**
```json
{ "auction_item_id": 19, "buyer_id": 21, "bid_amount": 3100000 }
```

---

### 👤 Buyers  `/api/buyers`
| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/buyers` | List all buyers |
| GET | `/api/buyers/:id` | Buyer details |
| GET | `/api/buyers/:id/purchases` | Purchase history (uses `vw_buyer_purchases`) |
| GET | `/api/buyers/:id/total-spent` | Total spent (uses `fn_get_buyer_total`) |
| POST | `/api/buyers` | Register buyer (calls `proc_add_buyer`) |
| PUT | `/api/buyers/:id` | Update buyer |
| DELETE | `/api/buyers/:id` | Delete buyer |

---

### 💳 Payments  `/api/payments`
| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/payments` | All payments |
| GET | `/api/payments/:id` | Payment details |
| POST | `/api/payments` | Process payment (calls `proc_process_payment`) |

**POST /api/payments body:**
```json
{ "bid_id": 21, "amount": 3100000, "payment_mode": "Cheque" }
```
> `payment_mode` must be one of: `Cash`, `Card`, `Online`, `Cheque`

---

### 🏛️ Galleries & Exhibitions  `/api/galleries`
| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/galleries` | All galleries with exhibition summary (uses `vw_gallery_exhibitions`) |
| GET | `/api/galleries/:id` | Gallery details |
| GET | `/api/galleries/:id/exhibitions` | Exhibitions for gallery |
| GET | `/api/galleries/exhibitions` | All exhibitions |
| POST | `/api/galleries` | Create gallery |
| POST | `/api/galleries/exhibitions` | Create exhibition |

---

### 📊 Analytics  `/api/analytics`
| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/analytics/dashboard` | KPI summary (artworks, buyers, active auctions, revenue) |
| GET | `/api/analytics/top-buyers` | Buyers ranked by spending (window fn) |
| GET | `/api/analytics/top-artists` | Artists ranked by portfolio value (window fn) |
| GET | `/api/analytics/categories` | Category breakdown |
| GET | `/api/analytics/running-revenue` | Running total of payments (window fn) |
| GET | `/api/analytics/bid-rankings` | Bids ranked per auction item (window fn) |
| GET | `/api/analytics/ownership` | Current ownership (`vw_current_ownership`) |

---

## Project Structure
```
art-gallery-backend/
├── server.js                  # Entry point
├── .env.example               # Environment template
├── package.json
├── db/
│   └── connection.js          # Oracle pool + helpers
├── middleware/
│   └── errorHandler.js        # Global error handler
├── controllers/
│   ├── artistController.js
│   ├── artworkController.js
│   ├── auctionController.js
│   ├── bidController.js
│   ├── buyerController.js
│   ├── paymentController.js
│   ├── galleryController.js
│   └── analyticsController.js
└── routes/
    ├── artists.js
    ├── artworks.js
    ├── auctions.js
    ├── bids.js
    ├── buyers.js
    ├── payments.js
    ├── galleries.js
    └── analytics.js
```

## DB Objects Used
- **Views:** `vw_artwork_details`, `vw_gallery_exhibitions`, `vw_active_auctions`, `vw_buyer_purchases`, `vw_current_ownership`, `vw_auction_results`
- **Procedures:** `proc_add_artist`, `proc_add_artwork`, `proc_add_buyer`, `proc_place_bid`, `proc_process_payment`, `proc_close_auction`
- **Functions:** `fn_get_highest_bid`, `fn_get_buyer_total`, `fn_get_artist_artwork_count`, `fn_get_auction_status`, `fn_get_current_owner`
