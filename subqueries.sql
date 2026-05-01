SET DEFINE OFF

-- ============================================
-- PHASE 4: CORE SQL QUERIES
-- Art Gallery & Auction House Management System
-- Aryan Thakkar | Tulika Jain | Vanshaj Sharma
-- UCS310: DBMS Project | Thapar Institute
-- ============================================


-- ============================================
-- 4.1 BASIC SELECT QUERIES
-- ============================================

-- Q1: List all artists
SELECT
    artist_id,
    name,
    country,
    birth_year
FROM artist
ORDER BY name;

-- Q2: List all artworks with base price
SELECT
    artwork_id,
    title,
    year_created,
    type,
    base_price
FROM artwork
ORDER BY base_price DESC;

-- Q3: List all active auctions
SELECT
    auction_id,
    start_date,
    end_date,
    status
FROM auction
WHERE status = 'Active'
ORDER BY start_date;

-- Q4: List all closed auctions
SELECT
    auction_id,
    start_date,
    end_date,
    status
FROM auction
WHERE status = 'Closed'
ORDER BY start_date;

-- Q5: List all buyers
SELECT
    buyer_id,
    name,
    contact,
    email
FROM buyer
ORDER BY name;

-- Q6: List all payments
SELECT
    payment_id,
    bid_id,
    amount,
    payment_date,
    payment_mode
FROM payment
ORDER BY payment_date;

-- Q7: List all galleries
SELECT
    gallery_id,
    name,
    location,
    contact
FROM gallery
ORDER BY location;

-- Q8: List all staff members with their role
SELECT
    staff_id,
    name,
    role,
    contact
FROM staff
ORDER BY role;

-- Q9: List all categories
SELECT
    category_id,
    category_name
FROM category
ORDER BY category_name;

-- Q10: List all ownership records
SELECT
    ownership_id,
    artwork_id,
    owner_name,
    ownership_start_date,
    ownership_end_date
FROM ownership
ORDER BY ownership_start_date;


-- ============================================
-- 4.2 JOIN QUERIES
-- ============================================

-- Q11: List all artworks with artist name and category
SELECT
    aw.artwork_id,
    aw.title,
    aw.year_created,
    aw.type,
    aw.base_price,
    ar.name         AS artist_name,
    ar.country,
    c.category_name
FROM   artwork   aw
JOIN   artist    ar ON ar.artist_id  = aw.artist_id
JOIN   category  c  ON c.category_id = aw.category_id
ORDER BY ar.name;

-- Q12: List all exhibitions with gallery name and location
SELECT
    e.exhibition_id,
    e.title         AS exhibition_title,
    e.start_date,
    e.end_date,
    g.name          AS gallery_name,
    g.location
FROM   exhibition  e
JOIN   gallery     g ON g.gallery_id = e.gallery_id
ORDER BY e.start_date;

-- Q13: List all auction items with artwork and auction details
SELECT
    ai.auction_item_id,
    aw.title        AS artwork_title,
    aw.type,
    ai.starting_price,
    a.start_date    AS auction_start,
    a.end_date      AS auction_end,
    a.status
FROM   auction_item  ai
JOIN   auction       a  ON a.auction_id  = ai.auction_id
JOIN   artwork       aw ON aw.artwork_id = ai.artwork_id
ORDER BY a.start_date;

-- Q14: List all bids with buyer name and artwork title
SELECT
    b.bid_id,
    aw.title        AS artwork_title,
    bu.name         AS buyer_name,
    b.bid_amount,
    b.bid_time,
    a.status        AS auction_status
FROM   bid           b
JOIN   auction_item  ai ON ai.auction_item_id = b.auction_item_id
JOIN   artwork       aw ON aw.artwork_id      = ai.artwork_id
JOIN   buyer         bu ON bu.buyer_id        = b.buyer_id
JOIN   auction       a  ON a.auction_id       = ai.auction_id
ORDER BY b.bid_amount DESC;

-- Q15: List all payments with buyer name and artwork
SELECT
    p.payment_id,
    bu.name         AS buyer_name,
    aw.title        AS artwork_title,
    p.amount,
    p.payment_date,
    p.payment_mode
FROM   payment       p
JOIN   bid           b  ON b.bid_id           = p.bid_id
JOIN   buyer         bu ON bu.buyer_id        = b.buyer_id
JOIN   auction_item  ai ON ai.auction_item_id = b.auction_item_id
JOIN   artwork       aw ON aw.artwork_id      = ai.artwork_id
ORDER BY p.payment_date;

-- Q16: List ownership history with artwork and artist details
SELECT
    o.ownership_id,
    aw.title            AS artwork_title,
    ar.name             AS artist_name,
    o.owner_name,
    o.ownership_start_date,
    o.ownership_end_date
FROM   ownership  o
JOIN   artwork    aw ON aw.artwork_id = o.artwork_id
JOIN   artist     ar ON ar.artist_id  = aw.artist_id
ORDER BY o.ownership_start_date;

-- Q17: List auctions with staff name who managed them
SELECT
    a.auction_id,
    a.start_date,
    a.end_date,
    a.status,
    s.name          AS managed_by,
    s.role
FROM   auction  a
JOIN   staff    s ON s.staff_id = a.staff_id
ORDER BY a.start_date;

-- Q18: Full auction report joining all related tables
SELECT
    a.auction_id,
    a.status,
    s.name          AS auctioneer,
    aw.title        AS artwork,
    ar.name         AS artist,
    ai.starting_price,
    b.bid_amount    AS winning_bid,
    bu.name         AS buyer,
    p.payment_mode
FROM   auction       a
JOIN   staff         s  ON s.staff_id         = a.staff_id
JOIN   auction_item  ai ON ai.auction_id      = a.auction_id
JOIN   artwork       aw ON aw.artwork_id      = ai.artwork_id
JOIN   artist        ar ON ar.artist_id       = aw.artist_id
JOIN   bid           b  ON b.auction_item_id  = ai.auction_item_id
JOIN   payment       p  ON p.bid_id           = b.bid_id
JOIN   buyer         bu ON bu.buyer_id        = b.buyer_id
ORDER BY a.auction_id;


-- ============================================
-- 4.3 AGGREGATE FUNCTION QUERIES
-- ============================================

-- Q19: Overall payment summary
SELECT
    COUNT(*)            AS total_payments,
    SUM(amount)         AS total_revenue,
    ROUND(AVG(amount),2) AS avg_payment,
    MAX(amount)         AS highest_payment,
    MIN(amount)         AS lowest_payment
FROM payment;

-- Q20: Total artworks and portfolio value per artist
SELECT
    ar.name                         AS artist_name,
    ar.country,
    COUNT(aw.artwork_id)            AS total_artworks,
    SUM(aw.base_price)              AS total_portfolio_value,
    ROUND(AVG(aw.base_price), 2)    AS avg_artwork_price,
    MAX(aw.base_price)              AS most_expensive
FROM   artist    ar
LEFT JOIN artwork aw ON aw.artist_id = ar.artist_id
GROUP BY ar.artist_id, ar.name, ar.country
ORDER BY total_portfolio_value DESC;

-- Q21: Total bids and highest bid per auction item
SELECT
    ai.auction_item_id,
    aw.title                AS artwork_title,
    ai.starting_price,
    COUNT(b.bid_id)         AS total_bids,
    MAX(b.bid_amount)       AS highest_bid,
    MIN(b.bid_amount)       AS lowest_bid,
    ROUND(AVG(b.bid_amount),2) AS avg_bid
FROM   auction_item  ai
JOIN   artwork       aw ON aw.artwork_id      = ai.artwork_id
LEFT JOIN bid        b  ON b.auction_item_id  = ai.auction_item_id
GROUP BY ai.auction_item_id, aw.title, ai.starting_price
ORDER BY highest_bid DESC;

-- Q22: Revenue per payment mode
SELECT
    payment_mode,
    COUNT(*)            AS total_transactions,
    SUM(amount)         AS total_amount,
    ROUND(AVG(amount),2) AS avg_amount
FROM payment
GROUP BY payment_mode
ORDER BY total_amount DESC;

-- Q23: Auctions managed per staff member
SELECT
    s.name                  AS staff_name,
    s.role,
    COUNT(a.auction_id)     AS total_auctions,
    SUM(CASE WHEN a.status = 'Closed'
        THEN 1 ELSE 0 END)  AS closed_auctions,
    SUM(CASE WHEN a.status = 'Active'
        THEN 1 ELSE 0 END)  AS active_auctions
FROM   staff    s
LEFT JOIN auction a ON a.staff_id = s.staff_id
GROUP BY s.staff_id, s.name, s.role
ORDER BY total_auctions DESC;

-- Q24: Total spending per buyer
SELECT
    bu.name                 AS buyer_name,
    COUNT(p.payment_id)     AS total_purchases,
    SUM(p.amount)           AS total_spent,
    MAX(p.amount)           AS highest_purchase
FROM   buyer    bu
JOIN   bid      b  ON b.buyer_id = bu.buyer_id
JOIN   payment  p  ON p.bid_id   = b.bid_id
GROUP BY bu.buyer_id, bu.name
ORDER BY total_spent DESC;

-- Q25: Total artworks per category
SELECT
    c.category_name,
    COUNT(aw.artwork_id)        AS total_artworks,
    SUM(aw.base_price)          AS total_value,
    ROUND(AVG(aw.base_price),2) AS avg_price,
    MAX(aw.base_price)          AS max_price
FROM   category  c
LEFT JOIN artwork aw ON aw.category_id = c.category_id
GROUP BY c.category_id, c.category_name
ORDER BY total_artworks DESC;


-- ============================================
-- 4.4 SUBQUERIES
-- ============================================

-- Q26: Artworks never put up for auction
SELECT
    artwork_id,
    title,
    type,
    base_price
FROM artwork
WHERE artwork_id NOT IN (
    SELECT artwork_id
    FROM   auction_item
)
ORDER BY base_price DESC;

-- Q27: Buyers who have never placed a bid
SELECT
    buyer_id,
    name,
    contact,
    email
FROM buyer
WHERE buyer_id NOT IN (
    SELECT DISTINCT buyer_id
    FROM   bid
)
ORDER BY name;

-- Q28: Most expensive artwork ever sold
SELECT
    aw.title,
    ar.name         AS artist_name,
    p.amount        AS sold_for,
    bu.name         AS sold_to
FROM   artwork       aw
JOIN   artist        ar ON ar.artist_id      = aw.artist_id
JOIN   auction_item  ai ON ai.artwork_id     = aw.artwork_id
JOIN   bid           b  ON b.auction_item_id = ai.auction_item_id
JOIN   payment       p  ON p.bid_id          = b.bid_id
JOIN   buyer         bu ON bu.buyer_id       = b.buyer_id
WHERE  p.amount = (
    SELECT MAX(amount) FROM payment
);

-- Q29: Artists with artworks above average base price
SELECT
    ar.name         AS artist_name,
    aw.title,
    aw.base_price,
    ROUND((SELECT AVG(base_price)
           FROM artwork), 2) AS overall_avg_price
FROM   artwork  aw
JOIN   artist   ar ON ar.artist_id = aw.artist_id
WHERE  aw.base_price > (
    SELECT AVG(base_price) FROM artwork
)
ORDER BY aw.base_price DESC;

-- Q30: Galleries that have hosted more than 1 exhibition
SELECT
    g.name          AS gallery_name,
    g.location,
    COUNT(e.exhibition_id) AS total_exhibitions
FROM   gallery     g
JOIN   exhibition  e ON e.gallery_id = g.gallery_id
GROUP BY g.gallery_id, g.name, g.location
HAVING COUNT(e.exhibition_id) > 1
ORDER BY total_exhibitions DESC;

-- Q31: Artworks whose base price is higher
-- than the most expensive sold artwork
SELECT
    aw.title,
    ar.name         AS artist_name,
    aw.base_price
FROM   artwork  aw
JOIN   artist   ar ON ar.artist_id = aw.artist_id
WHERE  aw.base_price > (
    SELECT MAX(p.amount)
    FROM   payment       p
    JOIN   bid           b  ON b.bid_id          = p.bid_id
    JOIN   auction_item  ai ON ai.auction_item_id = b.auction_item_id
)
ORDER BY aw.base_price DESC;

-- Q32: Staff who have managed at least one closed auction
SELECT
    staff_id,
    name,
    role
FROM staff
WHERE staff_id IN (
    SELECT DISTINCT staff_id
    FROM   auction
    WHERE  status = 'Closed'
)
ORDER BY name;


-- ============================================
-- 4.5 GROUP BY AND HAVING QUERIES
-- ============================================

-- Q33: Buyers who spent more than 2,000,000 total
SELECT
    bu.name             AS buyer_name,
    COUNT(p.payment_id) AS total_purchases,
    SUM(p.amount)       AS total_spent
FROM   buyer    bu
JOIN   bid      b  ON b.buyer_id = bu.buyer_id
JOIN   payment  p  ON p.bid_id   = b.bid_id
GROUP BY bu.buyer_id, bu.name
HAVING SUM(p.amount) > 2000000
ORDER BY total_spent DESC;

-- Q34: Categories with more than 2 artworks
SELECT
    c.category_name,
    COUNT(aw.artwork_id)    AS total_artworks,
    SUM(aw.base_price)      AS total_value
FROM   category  c
JOIN   artwork   aw ON aw.category_id = c.category_id
GROUP BY c.category_id, c.category_name
HAVING COUNT(aw.artwork_id) > 2
ORDER BY total_artworks DESC;

-- Q35: Auction items that received more than 1 bid
SELECT
    ai.auction_item_id,
    aw.title            AS artwork_title,
    COUNT(b.bid_id)     AS total_bids,
    MAX(b.bid_amount)   AS highest_bid
FROM   auction_item  ai
JOIN   artwork       aw ON aw.artwork_id     = ai.artwork_id
JOIN   bid           b  ON b.auction_item_id = ai.auction_item_id
GROUP BY ai.auction_item_id, aw.title
HAVING COUNT(b.bid_id) > 1
ORDER BY total_bids DESC;

-- Q36: Artists with total portfolio value above 3,000,000
SELECT
    ar.name                 AS artist_name,
    ar.country,
    COUNT(aw.artwork_id)    AS total_artworks,
    SUM(aw.base_price)      AS portfolio_value
FROM   artist    ar
JOIN   artwork   aw ON aw.artist_id = ar.artist_id
GROUP BY ar.artist_id, ar.name, ar.country
HAVING SUM(aw.base_price) > 3000000
ORDER BY portfolio_value DESC;

-- Q37: Galleries with more than 1 exhibition
SELECT
    g.name                      AS gallery_name,
    g.location,
    COUNT(e.exhibition_id)      AS total_exhibitions
FROM   gallery     g
JOIN   exhibition  e ON e.gallery_id = g.gallery_id
GROUP BY g.gallery_id, g.name, g.location
HAVING COUNT(e.exhibition_id) > 1
ORDER BY total_exhibitions DESC;


-- ============================================
-- 4.6 DATE BASED FILTER QUERIES
-- ============================================

-- Q38: Exhibitions currently active today
SELECT
    e.exhibition_id,
    e.title,
    e.start_date,
    e.end_date,
    g.name      AS gallery_name
FROM   exhibition  e
JOIN   gallery     g ON g.gallery_id = e.gallery_id
WHERE  SYSDATE BETWEEN e.start_date AND e.end_date;

-- Q39: Auctions that ended in 2024
SELECT
    auction_id,
    start_date,
    end_date,
    status
FROM auction
WHERE EXTRACT(YEAR FROM end_date) = 2024
ORDER BY end_date;

-- Q40: Payments made in first quarter of 2024
SELECT
    p.payment_id,
    bu.name         AS buyer_name,
    p.amount,
    p.payment_date,
    p.payment_mode
FROM   payment  p
JOIN   bid      b  ON b.bid_id    = p.bid_id
JOIN   buyer    bu ON bu.buyer_id = b.buyer_id
WHERE  p.payment_date BETWEEN DATE '2024-01-01'
                          AND DATE '2024-03-31'
ORDER BY p.payment_date;

-- Q41: Artworks created before year 1900
SELECT
    aw.title,
    aw.year_created,
    aw.type,
    aw.base_price,
    ar.name         AS artist_name
FROM   artwork  aw
JOIN   artist   ar ON ar.artist_id = aw.artist_id
WHERE  aw.year_created < 1900
ORDER BY aw.year_created;

-- Q42: Artworks created in the 20th century
SELECT
    aw.title,
    aw.year_created,
    aw.type,
    aw.base_price,
    ar.name         AS artist_name
FROM   artwork  aw
JOIN   artist   ar ON ar.artist_id = aw.artist_id
WHERE  aw.year_created BETWEEN 1900 AND 1999
ORDER BY aw.year_created;

-- Q43: Current ownership records (still active)
SELECT
    o.owner_name,
    aw.title        AS artwork_title,
    ar.name         AS artist_name,
    o.ownership_start_date
FROM   ownership  o
JOIN   artwork    aw ON aw.artwork_id = o.artwork_id
JOIN   artist     ar ON ar.artist_id  = aw.artist_id
WHERE  o.ownership_end_date = DATE '2099-12-31'
ORDER BY o.ownership_start_date;

-- Q44: Bids placed in January 2024
SELECT
    b.bid_id,
    aw.title        AS artwork_title,
    bu.name         AS buyer_name,
    b.bid_amount,
    b.bid_time
FROM   bid           b
JOIN   auction_item  ai ON ai.auction_item_id = b.auction_item_id
JOIN   artwork       aw ON aw.artwork_id      = ai.artwork_id
JOIN   buyer         bu ON bu.buyer_id        = b.buyer_id
WHERE  b.bid_time >= TIMESTAMP '2024-01-01 00:00:00'
AND    b.bid_time <  TIMESTAMP '2024-02-01 00:00:00'
ORDER BY b.bid_time;


-- ============================================
-- 4.7 WINDOW FUNCTION QUERIES
-- ============================================

-- Q45: Rank artists by total portfolio value
SELECT
    ar.name                 AS artist_name,
    ar.country,
    SUM(aw.base_price)      AS portfolio_value,
    RANK() OVER (
        ORDER BY SUM(aw.base_price) DESC
    )                       AS portfolio_rank
FROM   artist   ar
JOIN   artwork  aw ON aw.artist_id = ar.artist_id
GROUP BY ar.artist_id, ar.name, ar.country
ORDER BY portfolio_rank;

-- Q46: Rank bids within each auction item
SELECT
    aw.title            AS artwork_title,
    bu.name             AS buyer_name,
    b.bid_amount,
    b.bid_time,
    RANK() OVER (
        PARTITION BY b.auction_item_id
        ORDER BY b.bid_amount DESC
    )                   AS bid_rank
FROM   bid           b
JOIN   auction_item  ai ON ai.auction_item_id = b.auction_item_id
JOIN   artwork       aw ON aw.artwork_id      = ai.artwork_id
JOIN   buyer         bu ON bu.buyer_id        = b.buyer_id
ORDER BY aw.title, bid_rank;

-- Q47: Running total of all payments over time
SELECT
    p.payment_date,
    bu.name             AS buyer_name,
    aw.title            AS artwork_title,
    p.amount,
    SUM(p.amount) OVER (
        ORDER BY p.payment_date
        ROWS BETWEEN UNBOUNDED PRECEDING
                 AND CURRENT ROW
    )                   AS running_total
FROM   payment       p
JOIN   bid           b  ON b.bid_id           = p.bid_id
JOIN   buyer         bu ON bu.buyer_id        = b.buyer_id
JOIN   auction_item  ai ON ai.auction_item_id = b.auction_item_id
JOIN   artwork       aw ON aw.artwork_id      = ai.artwork_id
ORDER BY p.payment_date;

-- Q48: Rank buyers by total amount spent
SELECT
    bu.name             AS buyer_name,
    SUM(p.amount)       AS total_spent,
    DENSE_RANK() OVER (
        ORDER BY SUM(p.amount) DESC
    )                   AS spending_rank
FROM   buyer    bu
JOIN   bid      b  ON b.buyer_id = bu.buyer_id
JOIN   payment  p  ON p.bid_id   = b.bid_id
GROUP BY bu.buyer_id, bu.name
ORDER BY spending_rank;

-- Q49: Each bid vs average bid for that auction item
SELECT
    aw.title                AS artwork_title,
    bu.name                 AS buyer_name,
    b.bid_amount,
    ROUND(AVG(b.bid_amount) OVER (
        PARTITION BY b.auction_item_id
    ), 2)                   AS avg_bid_for_item,
    b.bid_amount - ROUND(AVG(b.bid_amount) OVER (
        PARTITION BY b.auction_item_id
    ), 2)                   AS diff_from_avg
FROM   bid           b
JOIN   auction_item  ai ON ai.auction_item_id = b.auction_item_id
JOIN   artwork       aw ON aw.artwork_id      = ai.artwork_id
JOIN   buyer         bu ON bu.buyer_id        = b.buyer_id
ORDER BY aw.title, b.bid_amount DESC;

-- Q50: Row number for each payment per buyer
SELECT
    bu.name             AS buyer_name,
    aw.title            AS artwork_title,
    p.amount,
    p.payment_date,
    ROW_NUMBER() OVER (
        PARTITION BY bu.buyer_id
        ORDER BY p.payment_date
    )                   AS purchase_number
FROM   payment       p
JOIN   bid           b  ON b.bid_id           = p.bid_id
JOIN   buyer         bu ON bu.buyer_id        = b.buyer_id
JOIN   auction_item  ai ON ai.auction_item_id = b.auction_item_id
JOIN   artwork       aw ON aw.artwork_id      = ai.artwork_id
ORDER BY bu.name, purchase_number;


-- ============================================
-- VERIFY ALL QUERIES COMPLETED
-- ============================================
SELECT 'Phase 4 Complete - All 50 queries executed' AS status FROM dual;