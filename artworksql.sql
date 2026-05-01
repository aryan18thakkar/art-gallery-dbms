SET DEFINE OFF

-- ============================================
-- ART GALLERY & AUCTION HOUSE MANAGEMENT SYSTEM
-- Aryan Thakkar | Tulika Jain | Vanshaj Sharma
-- UCS310: DBMS Project | Thapar Institute
-- COMPLETE SCRIPT: STEP 1 + STEP 2 + STEP 3
-- ============================================


-- ============================================
-- STEP 1: DDL (TABLE CREATION)
-- Create all 12 tables in dependency order
-- ============================================

CREATE TABLE artist (
    artist_id   NUMBER          PRIMARY KEY,
    name        VARCHAR2(100)   NOT NULL,
    country     VARCHAR2(50),
    birth_year  NUMBER(4)       CHECK (birth_year > 0)
);

CREATE TABLE category (
    category_id    NUMBER        PRIMARY KEY,
    category_name  VARCHAR2(50)  NOT NULL UNIQUE
);

CREATE TABLE gallery (
    gallery_id  NUMBER          PRIMARY KEY,
    name        VARCHAR2(100)   NOT NULL,
    location    VARCHAR2(100),
    contact     VARCHAR2(50)
);

CREATE TABLE staff (
    staff_id  NUMBER         PRIMARY KEY,
    name      VARCHAR2(100)  NOT NULL,
    role      VARCHAR2(50),
    contact   VARCHAR2(15)
);

CREATE TABLE artwork (
    artwork_id    NUMBER          PRIMARY KEY,
    title         VARCHAR2(150)   NOT NULL,
    year_created  NUMBER(4),
    type          VARCHAR2(50),
    base_price    NUMBER(10,2)    CHECK (base_price > 0),
    artist_id     NUMBER          NOT NULL,
    category_id   NUMBER,
    CONSTRAINT fk_artwork_artist
        FOREIGN KEY (artist_id)   REFERENCES artist(artist_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_artwork_category
        FOREIGN KEY (category_id) REFERENCES category(category_id)
        ON DELETE SET NULL
);

CREATE TABLE exhibition (
    exhibition_id  NUMBER          PRIMARY KEY,
    title          VARCHAR2(150)   NOT NULL,
    start_date     DATE,
    end_date       DATE,
    gallery_id     NUMBER,
    CONSTRAINT fk_exhibition_gallery
        FOREIGN KEY (gallery_id) REFERENCES gallery(gallery_id)
        ON DELETE SET NULL,
    CONSTRAINT chk_exh_dates
        CHECK (end_date >= start_date)
);

CREATE TABLE auction (
    auction_id  NUMBER          PRIMARY KEY,
    start_date  DATE            NOT NULL,
    end_date    DATE            NOT NULL,
    status      VARCHAR2(20)    CHECK (status IN ('Active', 'Closed')),
    staff_id    NUMBER,
    CONSTRAINT fk_auction_staff
        FOREIGN KEY (staff_id) REFERENCES staff(staff_id)
        ON DELETE SET NULL,
    CONSTRAINT chk_auction_dates
        CHECK (end_date >= start_date)
);

CREATE TABLE auction_item (
    auction_item_id  NUMBER          PRIMARY KEY,
    auction_id       NUMBER          NOT NULL,
    artwork_id       NUMBER          NOT NULL,
    starting_price   NUMBER(10,2)    CHECK (starting_price > 0),
    CONSTRAINT fk_aitem_auction
        FOREIGN KEY (auction_id)  REFERENCES auction(auction_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_aitem_artwork
        FOREIGN KEY (artwork_id)  REFERENCES artwork(artwork_id)
        ON DELETE CASCADE
);

CREATE TABLE buyer (
    buyer_id  NUMBER          PRIMARY KEY,
    name      VARCHAR2(100)   NOT NULL,
    contact   VARCHAR2(15),
    email     VARCHAR2(100)   UNIQUE
);

CREATE TABLE bid (
    bid_id           NUMBER          PRIMARY KEY,
    auction_item_id  NUMBER          NOT NULL,
    buyer_id         NUMBER          NOT NULL,
    bid_amount       NUMBER(10,2)    CHECK (bid_amount > 0),
    bid_time         TIMESTAMP       DEFAULT SYSTIMESTAMP,
    CONSTRAINT fk_bid_aitem
        FOREIGN KEY (auction_item_id) REFERENCES auction_item(auction_item_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_bid_buyer
        FOREIGN KEY (buyer_id) REFERENCES buyer(buyer_id)
        ON DELETE CASCADE
);

CREATE TABLE payment (
    payment_id    NUMBER          PRIMARY KEY,
    bid_id        NUMBER          UNIQUE NOT NULL,
    amount        NUMBER(10,2)    CHECK (amount > 0),
    payment_date  DATE            DEFAULT SYSDATE,
    payment_mode  VARCHAR2(20),
    CONSTRAINT fk_payment_bid
        FOREIGN KEY (bid_id) REFERENCES bid(bid_id)
        ON DELETE CASCADE,
    CONSTRAINT chk_payment_mode
        CHECK (payment_mode IN ('Cash', 'Card', 'Online', 'Cheque'))
);

CREATE TABLE ownership (
    ownership_id          NUMBER          PRIMARY KEY,
    artwork_id            NUMBER          NOT NULL,
    owner_name            VARCHAR2(100),
    ownership_start_date  DATE            UNIQUE,
    ownership_end_date    DATE,
    CONSTRAINT fk_ownership_artwork
        FOREIGN KEY (artwork_id) REFERENCES artwork(artwork_id)
        ON DELETE CASCADE,
    CONSTRAINT chk_ownership_dates
        CHECK (ownership_end_date >= ownership_start_date
               OR ownership_end_date IS NULL)
);


-- ============================================
-- STEP 2: SEQUENCES
-- One per table, starting at 21
-- ============================================

CREATE SEQUENCE artist_seq      START WITH 21 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE category_seq    START WITH 21 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE gallery_seq     START WITH 21 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE staff_seq       START WITH 21 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE artwork_seq     START WITH 21 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE exhibition_seq  START WITH 21 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE auction_seq     START WITH 21 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE auction_item_seq START WITH 21 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE buyer_seq       START WITH 21 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE bid_seq         START WITH 21 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE payment_seq     START WITH 21 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE ownership_seq   START WITH 21 INCREMENT BY 1 NOCACHE NOCYCLE;


-- ============================================
-- STEP 2: TRIGGERS (AUTO ID)
-- ============================================

CREATE OR REPLACE TRIGGER trg_artist_id
BEFORE INSERT ON artist FOR EACH ROW
BEGIN
  IF :NEW.artist_id IS NULL THEN
    :NEW.artist_id := artist_seq.NEXTVAL;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_category_id
BEFORE INSERT ON category FOR EACH ROW
BEGIN
  IF :NEW.category_id IS NULL THEN
    :NEW.category_id := category_seq.NEXTVAL;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_gallery_id
BEFORE INSERT ON gallery FOR EACH ROW
BEGIN
  IF :NEW.gallery_id IS NULL THEN
    :NEW.gallery_id := gallery_seq.NEXTVAL;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_staff_id
BEFORE INSERT ON staff FOR EACH ROW
BEGIN
  IF :NEW.staff_id IS NULL THEN
    :NEW.staff_id := staff_seq.NEXTVAL;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_artwork_id
BEFORE INSERT ON artwork FOR EACH ROW
BEGIN
  IF :NEW.artwork_id IS NULL THEN
    :NEW.artwork_id := artwork_seq.NEXTVAL;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_exhibition_id
BEFORE INSERT ON exhibition FOR EACH ROW
BEGIN
  IF :NEW.exhibition_id IS NULL THEN
    :NEW.exhibition_id := exhibition_seq.NEXTVAL;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_auction_id
BEFORE INSERT ON auction FOR EACH ROW
BEGIN
  IF :NEW.auction_id IS NULL THEN
    :NEW.auction_id := auction_seq.NEXTVAL;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_auction_item_id
BEFORE INSERT ON auction_item FOR EACH ROW
BEGIN
  IF :NEW.auction_item_id IS NULL THEN
    :NEW.auction_item_id := auction_item_seq.NEXTVAL;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_buyer_id
BEFORE INSERT ON buyer FOR EACH ROW
BEGIN
  IF :NEW.buyer_id IS NULL THEN
    :NEW.buyer_id := buyer_seq.NEXTVAL;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_bid_id
BEFORE INSERT ON bid FOR EACH ROW
BEGIN
  IF :NEW.bid_id IS NULL THEN
    :NEW.bid_id := bid_seq.NEXTVAL;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_payment_id
BEFORE INSERT ON payment FOR EACH ROW
BEGIN
  IF :NEW.payment_id IS NULL THEN
    :NEW.payment_id := payment_seq.NEXTVAL;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_ownership_id
BEFORE INSERT ON ownership FOR EACH ROW
BEGIN
  IF :NEW.ownership_id IS NULL THEN
    :NEW.ownership_id := ownership_seq.NEXTVAL;
  END IF;
END;
/


-- ============================================
-- STEP 2: TRIGGERS (BUSINESS LOGIC)
-- ============================================

CREATE OR REPLACE TRIGGER trg_auto_close_auction
BEFORE UPDATE ON auction FOR EACH ROW
BEGIN
  IF :NEW.end_date < SYSDATE AND :NEW.status = 'Active' THEN
    :NEW.status := 'Closed';
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_validate_bid_amount
BEFORE INSERT ON bid FOR EACH ROW
DECLARE
  v_starting_price auction_item.starting_price%TYPE;
  v_max_bid        bid.bid_amount%TYPE;
BEGIN
  SELECT starting_price INTO v_starting_price
  FROM   auction_item
  WHERE  auction_item_id = :NEW.auction_item_id;

  SELECT NVL(MAX(bid_amount), 0) INTO v_max_bid
  FROM   bid
  WHERE  auction_item_id = :NEW.auction_item_id;

  IF :NEW.bid_amount <= v_starting_price THEN
    RAISE_APPLICATION_ERROR(-20001,
      'Bid must exceed starting price: ' || v_starting_price);
  END IF;

  IF :NEW.bid_amount <= v_max_bid THEN
    RAISE_APPLICATION_ERROR(-20002,
      'Bid must exceed current highest bid: ' || v_max_bid);
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_check_auction_status
BEFORE INSERT ON bid FOR EACH ROW
DECLARE
  v_status auction.status%TYPE;
BEGIN
  SELECT a.status INTO v_status
  FROM   auction       a
  JOIN   auction_item  ai ON ai.auction_id = a.auction_id
  WHERE  ai.auction_item_id = :NEW.auction_item_id;

  IF v_status = 'Closed' THEN
    RAISE_APPLICATION_ERROR(-20003,
      'Cannot place a bid on a closed auction.');
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_auto_ownership
AFTER INSERT ON payment FOR EACH ROW
DECLARE
  v_artwork_id artwork.artwork_id%TYPE;
  v_buyer_name buyer.name%TYPE;
BEGIN
  SELECT ai.artwork_id, b.name
  INTO   v_artwork_id, v_buyer_name
  FROM   bid          bd
  JOIN   auction_item ai ON ai.auction_item_id = bd.auction_item_id
  JOIN   buyer        b  ON b.buyer_id         = bd.buyer_id
  WHERE  bd.bid_id = :NEW.bid_id;

  UPDATE ownership
  SET    ownership_end_date = SYSDATE - 1
  WHERE  artwork_id = v_artwork_id
  AND    ownership_end_date = DATE '2099-12-31';

  INSERT INTO ownership (
    ownership_id,
    artwork_id,
    owner_name,
    ownership_start_date,
    ownership_end_date
  ) VALUES (
    ownership_seq.NEXTVAL,
    v_artwork_id,
    v_buyer_name,
    SYSDATE,
    DATE '2099-12-31'
  );
END;
/

CREATE OR REPLACE TRIGGER trg_prevent_duplicate_payment
BEFORE INSERT ON payment FOR EACH ROW
DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count
  FROM   payment
  WHERE  bid_id = :NEW.bid_id;

  IF v_count > 0 THEN
    RAISE_APPLICATION_ERROR(-20004,
      'Payment already exists for this bid.');
  END IF;
END;
/


-- ============================================
-- STEP 3: SAMPLE DATA INSERTION
-- 20 rows per table in dependency order
-- ============================================

INSERT INTO artist VALUES (1,  'Raja Ravi Varma',      'India',        1848);
INSERT INTO artist VALUES (2,  'Amrita Sher-Gil',      'India',        1913);
INSERT INTO artist VALUES (3,  'Pablo Picasso',         'Spain',        1881);
INSERT INTO artist VALUES (4,  'Frida Kahlo',           'Mexico',       1907);
INSERT INTO artist VALUES (5,  'Nandalal Bose',         'India',        1882);
INSERT INTO artist VALUES (6,  'Vincent van Gogh',      'Netherlands',  1853);
INSERT INTO artist VALUES (7,  'Leonardo da Vinci',     'Italy',        1452);
INSERT INTO artist VALUES (8,  'Michelangelo',          'Italy',        1475);
INSERT INTO artist VALUES (9,  'Rembrandt',             'Netherlands',  1606);
INSERT INTO artist VALUES (10, 'Claude Monet',          'France',       1840);
INSERT INTO artist VALUES (11, 'Salvador Dali',         'Spain',        1904);
INSERT INTO artist VALUES (12, 'Wassily Kandinsky',     'Russia',       1866);
INSERT INTO artist VALUES (13, 'Jamini Roy',            'India',        1887);
INSERT INTO artist VALUES (14, 'M F Husain',            'India',        1915);
INSERT INTO artist VALUES (15, 'Tyeb Mehta',            'India',        1925);
INSERT INTO artist VALUES (16, 'Francis Newton Souza',  'India',        1924);
INSERT INTO artist VALUES (17, 'Akbar Padamsee',        'India',        1928);
INSERT INTO artist VALUES (18, 'Georgia OKeeffe',       'USA',          1887);
INSERT INTO artist VALUES (19, 'Paul Cezanne',          'France',       1839);
INSERT INTO artist VALUES (20, 'Henri Matisse',         'France',       1869);

INSERT INTO category VALUES (1,  'Painting');
INSERT INTO category VALUES (2,  'Sculpture');
INSERT INTO category VALUES (3,  'Photography');
INSERT INTO category VALUES (4,  'Digital Art');
INSERT INTO category VALUES (5,  'Watercolour');
INSERT INTO category VALUES (6,  'Sketch');
INSERT INTO category VALUES (7,  'Print');
INSERT INTO category VALUES (8,  'Fresco');
INSERT INTO category VALUES (9,  'Mosaic');
INSERT INTO category VALUES (10, 'Collage');
INSERT INTO category VALUES (11, 'Oil on Canvas');
INSERT INTO category VALUES (12, 'Acrylic');
INSERT INTO category VALUES (13, 'Charcoal');
INSERT INTO category VALUES (14, 'Pastel');
INSERT INTO category VALUES (15, 'Gouache');
INSERT INTO category VALUES (16, 'Ink Art');
INSERT INTO category VALUES (17, 'Mixed Media');
INSERT INTO category VALUES (18, 'Textile Art');
INSERT INTO category VALUES (19, 'Ceramic Art');
INSERT INTO category VALUES (20, 'Glass Art');

INSERT INTO gallery VALUES (1,  'National Gallery of Modern Art',  'New Delhi',  '011-23386111');
INSERT INTO gallery VALUES (2,  'Jehangir Art Gallery',            'Mumbai',     '022-22843989');
INSERT INTO gallery VALUES (3,  'Saffronart Gallery',              'Bangalore',  '080-41214000');
INSERT INTO gallery VALUES (4,  'Pundole Art Gallery',             'Chennai',    '044-28112233');
INSERT INTO gallery VALUES (5,  'Tao Art Gallery',                 'Mumbai',     '022-23516969');
INSERT INTO gallery VALUES (6,  'Vadehra Art Gallery',             'New Delhi',  '011-41755368');
INSERT INTO gallery VALUES (7,  'Gallery Espace',                  'New Delhi',  '011-23324145');
INSERT INTO gallery VALUES (8,  'Chemould Prescott Road',          'Mumbai',     '022-22000211');
INSERT INTO gallery VALUES (9,  'Nature Morte Gallery',            'New Delhi',  '011-43520896');
INSERT INTO gallery VALUES (10, 'Sakshi Gallery',                  'Mumbai',     '022-23521895');
INSERT INTO gallery VALUES (11, 'Aicon Gallery',                   'Kolkata',    '033-22817890');
INSERT INTO gallery VALUES (12, 'Birla Academy of Art',            'Kolkata',    '033-24663943');
INSERT INTO gallery VALUES (13, 'Lalit Kala Akademi',              'New Delhi',  '011-23387241');
INSERT INTO gallery VALUES (14, 'Triveni Kala Sangam',             'New Delhi',  '011-23711689');
INSERT INTO gallery VALUES (15, 'Cymroza Art Gallery',             'Mumbai',     '022-23673946');
INSERT INTO gallery VALUES (16, 'Art Alive Gallery',               'New Delhi',  '011-41661919');
INSERT INTO gallery VALUES (17, 'Threshold Art Gallery',           'New Delhi',  '011-26490070');
INSERT INTO gallery VALUES (18, 'Guild Art Gallery',               'Mumbai',     '022-22870861');
INSERT INTO gallery VALUES (19, 'Apparao Galleries',               'Chennai',    '044-43539090');
INSERT INTO gallery VALUES (20, 'Kerala Lalithakala Akademi',      'Thrissur',   '0487-2331069');

INSERT INTO staff VALUES (1,  'Rohan Verma',       'Auctioneer',    '9812345670');
INSERT INTO staff VALUES (2,  'Sneha Iyer',         'Curator',       '9723456781');
INSERT INTO staff VALUES (3,  'Karan Malhotra',     'Auctioneer',    '9634567892');
INSERT INTO staff VALUES (4,  'Priya Nair',         'Admin',         '9545678903');
INSERT INTO staff VALUES (5,  'Amit Sharma',        'Curator',       '9456789014');
INSERT INTO staff VALUES (6,  'Divya Menon',        'Auctioneer',    '9367890125');
INSERT INTO staff VALUES (7,  'Suresh Pillai',      'Security',      '9278901236');
INSERT INTO staff VALUES (8,  'Ananya Gupta',       'Receptionist',  '9189012347');
INSERT INTO staff VALUES (9,  'Vikash Tiwari',      'Curator',       '9090123458');
INSERT INTO staff VALUES (10, 'Meena Joshi',        'Admin',         '9901234569');
INSERT INTO staff VALUES (11, 'Rahul Saxena',       'Auctioneer',    '9812341111');
INSERT INTO staff VALUES (12, 'Pooja Bhatt',        'Curator',       '9723452222');
INSERT INTO staff VALUES (13, 'Sameer Desai',       'Security',      '9634563333');
INSERT INTO staff VALUES (14, 'Kavita Rao',         'Receptionist',  '9545674444');
INSERT INTO staff VALUES (15, 'Nitin Kulkarni',     'Admin',         '9456785555');
INSERT INTO staff VALUES (16, 'Sunita Pandey',      'Curator',       '9367896666');
INSERT INTO staff VALUES (17, 'Deepak Srivastava',  'Auctioneer',    '9278907777');
INSERT INTO staff VALUES (18, 'Asha Reddy',         'Receptionist',  '9189018888');
INSERT INTO staff VALUES (19, 'Manish Kapoor',      'Security',      '9090129999');
INSERT INTO staff VALUES (20, 'Rekha Singh',        'Admin',         '9901230000');

INSERT INTO artwork VALUES (1,  'Shakuntala',             1870, 'Painting',      1500000, 1,  1);
INSERT INTO artwork VALUES (2,  'The Tiller of the Soil', 1913, 'Painting',       800000, 2,  1);
INSERT INTO artwork VALUES (3,  'Guernica Study',          1937, 'Painting',      3200000, 3,  11);
INSERT INTO artwork VALUES (4,  'Self Portrait II',        1940, 'Painting',      2700000, 4,  1);
INSERT INTO artwork VALUES (5,  'Haripura Poster',         1938, 'Watercolour',    450000, 5,  5);
INSERT INTO artwork VALUES (6,  'Starry Night Sketch',     1889, 'Painting',      5000000, 6,  6);
INSERT INTO artwork VALUES (7,  'Damayanti',               1890, 'Painting',      1200000, 1,  1);
INSERT INTO artwork VALUES (8,  'Village Scene',           1920, 'Watercolour',    300000, 5,  5);
INSERT INTO artwork VALUES (9,  'Cubist Portrait',         1945, 'Painting',      1800000, 3,  1);
INSERT INTO artwork VALUES (10, 'Broken Column Study',     1944, 'Painting',      2100000, 4,  1);
INSERT INTO artwork VALUES (11, 'Water Lilies Series',     1906, 'Oil on Canvas', 4500000, 10, 11);
INSERT INTO artwork VALUES (12, 'The Persistence Study',   1931, 'Oil on Canvas', 3800000, 11, 11);
INSERT INTO artwork VALUES (13, 'Composition VIII',        1923, 'Acrylic',        950000, 12, 12);
INSERT INTO artwork VALUES (14, 'Santhali Women',          1930, 'Painting',       600000, 13, 1);
INSERT INTO artwork VALUES (15, 'Horses in Motion',        1980, 'Oil on Canvas', 2500000, 14, 11);
INSERT INTO artwork VALUES (16, 'Falling Figure',          1965, 'Painting',      3100000, 15, 1);
INSERT INTO artwork VALUES (17, 'Birth',                   1955, 'Oil on Canvas', 1700000, 16, 11);
INSERT INTO artwork VALUES (18, 'Metascape Blue',          1969, 'Acrylic',       1400000, 17, 12);
INSERT INTO artwork VALUES (19, 'Red Poppy',               1927, 'Oil on Canvas', 2900000, 18, 11);
INSERT INTO artwork VALUES (20, 'Mont Sainte Victoire',    1887, 'Oil on Canvas', 4200000, 19, 11);

INSERT INTO exhibition VALUES (1,  'Heritage of Indian Art',      DATE '2024-01-10', DATE '2024-01-30', 1);
INSERT INTO exhibition VALUES (2,  'Masters of the West',         DATE '2024-02-05', DATE '2024-02-25', 2);
INSERT INTO exhibition VALUES (3,  'Modern Expressions',          DATE '2024-03-01', DATE '2024-03-20', 3);
INSERT INTO exhibition VALUES (4,  'Colours and Canvas 2024',     DATE '2024-04-15', DATE '2024-05-05', 4);
INSERT INTO exhibition VALUES (5,  'Indian Contemporaries',       DATE '2024-05-10', DATE '2024-05-30', 5);
INSERT INTO exhibition VALUES (6,  'Abstract Visions',            DATE '2024-06-01', DATE '2024-06-20', 6);
INSERT INTO exhibition VALUES (7,  'Women in Art',                DATE '2024-07-05', DATE '2024-07-25', 7);
INSERT INTO exhibition VALUES (8,  'Landscape and Light',         DATE '2024-08-01', DATE '2024-08-21', 8);
INSERT INTO exhibition VALUES (9,  'Surrealism Revisited',        DATE '2024-09-10', DATE '2024-09-30', 9);
INSERT INTO exhibition VALUES (10, 'The Golden Palette',          DATE '2024-10-01', DATE '2024-10-20', 10);
INSERT INTO exhibition VALUES (11, 'Sculptures of Time',          DATE '2024-01-15', DATE '2024-02-01', 11);
INSERT INTO exhibition VALUES (12, 'Photography and Beyond',      DATE '2024-02-10', DATE '2024-03-01', 12);
INSERT INTO exhibition VALUES (13, 'Ink and Identity',            DATE '2024-03-15', DATE '2024-04-05', 13);
INSERT INTO exhibition VALUES (14, 'Pastel Dreams',               DATE '2024-04-20', DATE '2024-05-10', 14);
INSERT INTO exhibition VALUES (15, 'Ceramic Stories',             DATE '2024-05-15', DATE '2024-06-05', 15);
INSERT INTO exhibition VALUES (16, 'Mixed Media World',           DATE '2024-06-10', DATE '2024-06-30', 16);
INSERT INTO exhibition VALUES (17, 'Watercolour Wonders',         DATE '2024-07-01', DATE '2024-07-20', 17);
INSERT INTO exhibition VALUES (18, 'Ancient to Modern',           DATE '2024-08-05', DATE '2024-08-25', 18);
INSERT INTO exhibition VALUES (19, 'South Indian Masters',        DATE '2024-09-01', DATE '2024-09-21', 19);
INSERT INTO exhibition VALUES (20, 'Bengal School Retrospective', DATE '2024-10-10', DATE '2024-10-30', 20);

INSERT INTO auction VALUES (1,  DATE '2024-01-20', DATE '2024-01-22', 'Closed', 1);
INSERT INTO auction VALUES (2,  DATE '2024-02-01', DATE '2024-02-03', 'Closed', 3);
INSERT INTO auction VALUES (3,  DATE '2024-02-15', DATE '2024-02-17', 'Closed', 6);
INSERT INTO auction VALUES (4,  DATE '2024-03-05', DATE '2024-03-07', 'Closed', 11);
INSERT INTO auction VALUES (5,  DATE '2024-03-20', DATE '2024-03-22', 'Closed', 17);
INSERT INTO auction VALUES (6,  DATE '2024-04-01', DATE '2024-04-03', 'Closed', 1);
INSERT INTO auction VALUES (7,  DATE '2024-04-15', DATE '2024-04-17', 'Closed', 3);
INSERT INTO auction VALUES (8,  DATE '2024-05-01', DATE '2024-05-03', 'Closed', 6);
INSERT INTO auction VALUES (9,  DATE '2024-05-18', DATE '2024-05-20', 'Closed', 11);
INSERT INTO auction VALUES (10, DATE '2024-06-01', DATE '2024-06-03', 'Closed', 17);
INSERT INTO auction VALUES (11, DATE '2024-06-15', DATE '2024-06-17', 'Active', 1);
INSERT INTO auction VALUES (12, DATE '2024-07-01', DATE '2024-07-03', 'Active', 3);
INSERT INTO auction VALUES (13, DATE '2024-07-15', DATE '2024-07-17', 'Active', 6);
INSERT INTO auction VALUES (14, DATE '2024-08-01', DATE '2024-08-03', 'Active', 11);
INSERT INTO auction VALUES (15, DATE '2024-08-20', DATE '2024-08-22', 'Active', 17);
INSERT INTO auction VALUES (16, DATE '2024-09-01', DATE '2024-09-03', 'Active', 1);
INSERT INTO auction VALUES (17, DATE '2024-09-15', DATE '2024-09-17', 'Active', 3);
INSERT INTO auction VALUES (18, DATE '2024-10-01', DATE '2024-10-03', 'Active', 6);
INSERT INTO auction VALUES (19, DATE '2024-10-15', DATE '2024-10-17', 'Active', 11);
INSERT INTO auction VALUES (20, DATE '2024-11-01', DATE '2024-11-03', 'Active', 17);

INSERT INTO auction_item VALUES (1,  1,  1,  1600000);
INSERT INTO auction_item VALUES (2,  1,  6,  5200000);
INSERT INTO auction_item VALUES (3,  2,  3,  3300000);
INSERT INTO auction_item VALUES (4,  2,  4,  2800000);
INSERT INTO auction_item VALUES (5,  3,  11, 4600000);
INSERT INTO auction_item VALUES (6,  3,  12, 3900000);
INSERT INTO auction_item VALUES (7,  4,  2,   820000);
INSERT INTO auction_item VALUES (8,  4,  5,   460000);
INSERT INTO auction_item VALUES (9,  5,  13,  960000);
INSERT INTO auction_item VALUES (10, 5,  14,  610000);
INSERT INTO auction_item VALUES (11, 6,  7,  1250000);
INSERT INTO auction_item VALUES (12, 6,  8,   310000);
INSERT INTO auction_item VALUES (13, 7,  9,  1850000);
INSERT INTO auction_item VALUES (14, 7,  10, 2150000);
INSERT INTO auction_item VALUES (15, 8,  15, 2550000);
INSERT INTO auction_item VALUES (16, 8,  16, 3150000);
INSERT INTO auction_item VALUES (17, 9,  17, 1750000);
INSERT INTO auction_item VALUES (18, 9,  18, 1450000);
INSERT INTO auction_item VALUES (19, 10, 19, 2950000);
INSERT INTO auction_item VALUES (20, 10, 20, 4250000);

INSERT INTO buyer VALUES (1,  'Aditya Birla',      '9900112233', 'aditya.birla@artmail.com');
INSERT INTO buyer VALUES (2,  'Deepika Menon',      '9811223344', 'deepika.m@artmail.com');
INSERT INTO buyer VALUES (3,  'Rahul Singhania',    '9722334455', 'rahul.s@artmail.com');
INSERT INTO buyer VALUES (4,  'Nisha Kapoor',       '9633445566', 'nisha.k@artmail.com');
INSERT INTO buyer VALUES (5,  'Vikram Thapar',      '9544556677', 'vikram.t@artmail.com');
INSERT INTO buyer VALUES (6,  'Sonal Mehta',        '9455667788', 'sonal.m@artmail.com');
INSERT INTO buyer VALUES (7,  'Arjun Khanna',       '9366778899', 'arjun.k@artmail.com');
INSERT INTO buyer VALUES (8,  'Ritu Sharma',        '9277889900', 'ritu.s@artmail.com');
INSERT INTO buyer VALUES (9,  'Kabir Malhotra',     '9188990011', 'kabir.m@artmail.com');
INSERT INTO buyer VALUES (10, 'Anjali Bose',        '9099001122', 'anjali.b@artmail.com');
INSERT INTO buyer VALUES (11, 'Rajeev Krishnan',    '9900223344', 'rajeev.k@artmail.com');
INSERT INTO buyer VALUES (12, 'Sunita Agarwal',     '9811334455', 'sunita.a@artmail.com');
INSERT INTO buyer VALUES (13, 'Nikhil Patel',       '9722445566', 'nikhil.p@artmail.com');
INSERT INTO buyer VALUES (14, 'Preethi Nair',       '9633556677', 'preethi.n@artmail.com');
INSERT INTO buyer VALUES (15, 'Sameer Jain',        '9544667788', 'sameer.j@artmail.com');
INSERT INTO buyer VALUES (16, 'Kavya Reddy',        '9455778899', 'kavya.r@artmail.com');
INSERT INTO buyer VALUES (17, 'Rohit Choudhary',    '9366889900', 'rohit.c@artmail.com');
INSERT INTO buyer VALUES (18, 'Ishita Verma',       '9277990011', 'ishita.v@artmail.com');
INSERT INTO buyer VALUES (19, 'Tarun Bajaj',        '9188001122', 'tarun.b@artmail.com');
INSERT INTO buyer VALUES (20, 'Meghna Trivedi',     '9099112233', 'meghna.t@artmail.com');

INSERT INTO bid VALUES (1,  1,  1,  1650000, TIMESTAMP '2024-01-20 10:00:00');
INSERT INTO bid VALUES (2,  1,  2,  1720000, TIMESTAMP '2024-01-20 11:30:00');
INSERT INTO bid VALUES (3,  1,  3,  1800000, TIMESTAMP '2024-01-21 09:00:00');
INSERT INTO bid VALUES (4,  2,  4,  5300000, TIMESTAMP '2024-01-21 14:00:00');
INSERT INTO bid VALUES (5,  2,  5,  5500000, TIMESTAMP '2024-01-22 10:00:00');
INSERT INTO bid VALUES (6,  3,  6,  3400000, TIMESTAMP '2024-02-01 11:00:00');
INSERT INTO bid VALUES (7,  3,  7,  3600000, TIMESTAMP '2024-02-02 13:30:00');
INSERT INTO bid VALUES (8,  4,  8,  2850000, TIMESTAMP '2024-02-02 15:00:00');
INSERT INTO bid VALUES (9,  4,  9,  2950000, TIMESTAMP '2024-02-03 10:00:00');
INSERT INTO bid VALUES (10, 5,  10, 4700000, TIMESTAMP '2024-02-15 09:30:00');
INSERT INTO bid VALUES (11, 5,  11, 4850000, TIMESTAMP '2024-02-16 11:00:00');
INSERT INTO bid VALUES (12, 6,  12, 4000000, TIMESTAMP '2024-02-16 14:00:00');
INSERT INTO bid VALUES (13, 6,  13, 4150000, TIMESTAMP '2024-02-17 10:30:00');
INSERT INTO bid VALUES (14, 7,  1,   850000, TIMESTAMP '2024-03-05 10:00:00');
INSERT INTO bid VALUES (15, 7,  2,   900000, TIMESTAMP '2024-03-06 11:00:00');
INSERT INTO bid VALUES (16, 8,  3,   480000, TIMESTAMP '2024-03-06 14:00:00');
INSERT INTO bid VALUES (17, 9,  4,   990000, TIMESTAMP '2024-03-20 10:00:00');
INSERT INTO bid VALUES (18, 10, 5,   640000, TIMESTAMP '2024-03-21 13:00:00');
INSERT INTO bid VALUES (19, 11, 6,  1300000, TIMESTAMP '2024-04-01 10:00:00');
INSERT INTO bid VALUES (20, 12, 7,   330000, TIMESTAMP '2024-04-01 15:00:00');

INSERT INTO payment VALUES (1,  3,  1800000, DATE '2024-01-23', 'Online');
INSERT INTO payment VALUES (2,  5,  5500000, DATE '2024-01-23', 'Cheque');
INSERT INTO payment VALUES (3,  7,  3600000, DATE '2024-02-04', 'Card');
INSERT INTO payment VALUES (4,  9,  2950000, DATE '2024-02-04', 'Online');
INSERT INTO payment VALUES (5,  11, 4850000, DATE '2024-02-18', 'Cheque');
INSERT INTO payment VALUES (6,  13, 4150000, DATE '2024-02-18', 'Online');
INSERT INTO payment VALUES (7,  15,  900000, DATE '2024-03-08', 'Cash');
INSERT INTO payment VALUES (8,  16,  480000, DATE '2024-03-08', 'Card');
INSERT INTO payment VALUES (9,  17,  990000, DATE '2024-03-23', 'Online');
INSERT INTO payment VALUES (10, 18,  640000, DATE '2024-03-23', 'Cash');
INSERT INTO payment VALUES (11, 19, 1300000, DATE '2024-04-04', 'Cheque');
INSERT INTO payment VALUES (12, 20,  330000, DATE '2024-04-04', 'Card');
INSERT INTO payment VALUES (13, 1,  1650000, DATE '2024-01-22', 'Online');
INSERT INTO payment VALUES (14, 4,  5300000, DATE '2024-01-22', 'Cheque');
INSERT INTO payment VALUES (15, 6,  3400000, DATE '2024-02-03', 'Card');
INSERT INTO payment VALUES (16, 8,  2850000, DATE '2024-02-03', 'Online');
INSERT INTO payment VALUES (17, 10, 4700000, DATE '2024-02-17', 'Cheque');
INSERT INTO payment VALUES (18, 12, 4000000, DATE '2024-02-17', 'Cash');
INSERT INTO payment VALUES (19, 14,  850000, DATE '2024-03-07', 'Card');
INSERT INTO payment VALUES (20, 2,  1720000, DATE '2024-01-21', 'Online');

INSERT INTO ownership VALUES (1,  1,  'Aditya Birla',         DATE '2024-01-23', DATE '2099-12-31');
INSERT INTO ownership VALUES (2,  6,  'Vikram Thapar',         DATE '2024-01-24', DATE '2099-12-31');
INSERT INTO ownership VALUES (3,  3,  'Sonal Mehta',           DATE '2024-02-04', DATE '2099-12-31');
INSERT INTO ownership VALUES (4,  4,  'Kabir Malhotra',        DATE '2024-02-05', DATE '2099-12-31');
INSERT INTO ownership VALUES (5,  11, 'Anjali Bose',           DATE '2024-02-18', DATE '2099-12-31');
INSERT INTO ownership VALUES (6,  12, 'Rajeev Krishnan',       DATE '2024-02-19', DATE '2099-12-31');
INSERT INTO ownership VALUES (7,  2,  'Sunita Agarwal',        DATE '2024-03-08', DATE '2099-12-31');
INSERT INTO ownership VALUES (8,  5,  'Nikhil Patel',          DATE '2024-03-09', DATE '2099-12-31');
INSERT INTO ownership VALUES (9,  13, 'Preethi Nair',          DATE '2024-03-23', DATE '2099-12-31');
INSERT INTO ownership VALUES (10, 14, 'Sameer Jain',           DATE '2024-03-24', DATE '2099-12-31');
INSERT INTO ownership VALUES (11, 7,  'Kavya Reddy',           DATE '2024-04-04', DATE '2099-12-31');
INSERT INTO ownership VALUES (12, 8,  'Rohit Choudhary',       DATE '2024-04-05', DATE '2099-12-31');
INSERT INTO ownership VALUES (13, 15, 'National Gallery',      DATE '2005-06-01', DATE '2023-12-31');
INSERT INTO ownership VALUES (14, 16, 'Jehangir Art Gallery',  DATE '2010-03-15', DATE '2023-12-31');
INSERT INTO ownership VALUES (15, 17, 'Saffronart Gallery',    DATE '2008-09-20', DATE '2023-12-31');
INSERT INTO ownership VALUES (16, 18, 'Lalit Kala Akademi',    DATE '2012-01-10', DATE '2023-12-31');
INSERT INTO ownership VALUES (17, 9,  'Deepika Menon',         DATE '2022-07-14', DATE '2023-06-30');
INSERT INTO ownership VALUES (18, 10, 'Nisha Kapoor',          DATE '2021-11-05', DATE '2023-05-31');
INSERT INTO ownership VALUES (19, 19, 'Birla Academy of Art',  DATE '2015-04-22', DATE '2099-12-31');
INSERT INTO ownership VALUES (20, 20, 'Kerala Lalithakala',    DATE '2018-08-30', DATE '2099-12-31');

COMMIT;


-- ============================================
-- VERIFY EVERYTHING
-- ============================================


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


SET DEFINE OFF

-- ============================================
-- PHASE 5A: VIEWS
-- ============================================

-- View 1: Complete artwork details
CREATE OR REPLACE VIEW vw_artwork_details AS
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
JOIN   category  c  ON c.category_id = aw.category_id;

-- View 2: Gallery exhibition summary
CREATE OR REPLACE VIEW vw_gallery_exhibitions AS
SELECT
    g.gallery_id,
    g.name          AS gallery_name,
    g.location,
    COUNT(e.exhibition_id)  AS total_exhibitions,
    MIN(e.start_date)       AS first_exhibition,
    MAX(e.end_date)         AS last_exhibition
FROM   gallery     g
LEFT JOIN exhibition e ON e.gallery_id = g.gallery_id
GROUP BY g.gallery_id, g.name, g.location;

-- View 3: Active auctions with details
CREATE OR REPLACE VIEW vw_active_auctions AS
SELECT
    a.auction_id,
    a.start_date,
    a.end_date,
    a.status,
    s.name          AS auctioneer,
    aw.title        AS artwork_title,
    ai.starting_price,
    COUNT(b.bid_id) AS total_bids,
    MAX(b.bid_amount) AS current_highest_bid
FROM   auction       a
JOIN   staff         s  ON s.staff_id         = a.staff_id
JOIN   auction_item  ai ON ai.auction_id      = a.auction_id
JOIN   artwork       aw ON aw.artwork_id      = ai.artwork_id
LEFT JOIN bid        b  ON b.auction_item_id  = ai.auction_item_id
WHERE  a.status = 'Active'
GROUP BY
    a.auction_id, a.start_date, a.end_date,
    a.status, s.name, aw.title, ai.starting_price;

-- View 4: Buyer purchase history
CREATE OR REPLACE VIEW vw_buyer_purchases AS
SELECT
    bu.buyer_id,
    bu.name         AS buyer_name,
    bu.email,
    aw.title        AS artwork_title,
    ar.name         AS artist_name,
    p.amount,
    p.payment_date,
    p.payment_mode
FROM   buyer         bu
JOIN   bid           b  ON b.buyer_id         = bu.buyer_id
JOIN   payment       p  ON p.bid_id           = b.bid_id
JOIN   auction_item  ai ON ai.auction_item_id = b.auction_item_id
JOIN   artwork       aw ON aw.artwork_id      = ai.artwork_id
JOIN   artist        ar ON ar.artist_id       = aw.artist_id;

-- View 5: Current ownership status
CREATE OR REPLACE VIEW vw_current_ownership AS
SELECT
    o.ownership_id,
    aw.title        AS artwork_title,
    ar.name         AS artist_name,
    o.owner_name    AS current_owner,
    o.ownership_start_date
FROM   ownership  o
JOIN   artwork    aw ON aw.artwork_id = o.artwork_id
JOIN   artist     ar ON ar.artist_id  = aw.artist_id
WHERE  o.ownership_end_date = DATE '2099-12-31';

-- View 6: Auction results summary
CREATE OR REPLACE VIEW vw_auction_results AS
SELECT
    a.auction_id,
    a.start_date,
    a.end_date,
    a.status,
    s.name          AS auctioneer,
    aw.title        AS artwork_title,
    ai.starting_price,
    MAX(b.bid_amount) AS final_bid,
    bu.name         AS winning_buyer,
    p.amount        AS payment_amount,
    p.payment_mode
FROM   auction       a
JOIN   staff         s  ON s.staff_id         = a.staff_id
JOIN   auction_item  ai ON ai.auction_id      = a.auction_id
JOIN   artwork       aw ON aw.artwork_id      = ai.artwork_id
JOIN   bid           b  ON b.auction_item_id  = ai.auction_item_id
JOIN   payment       p  ON p.bid_id           = b.bid_id
JOIN   buyer         bu ON bu.buyer_id        = b.buyer_id
GROUP BY
    a.auction_id, a.start_date, a.end_date,
    a.status, s.name, aw.title, ai.starting_price,
    bu.name, p.amount, p.payment_mode;

-- Verify all views created
SELECT view_name
FROM   user_views
ORDER BY view_name;



SET DEFINE OFF

-- ============================================
-- PHASE 5B: STORED PROCEDURES
-- ============================================

-- Procedure 1: Add a new artist
CREATE OR REPLACE PROCEDURE proc_add_artist (
    p_name       IN artist.name%TYPE,
    p_country    IN artist.country%TYPE,
    p_birth_year IN artist.birth_year%TYPE
) IS
BEGIN
    INSERT INTO artist (artist_id, name, country, birth_year)
    VALUES (artist_seq.NEXTVAL, p_name, p_country, p_birth_year);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Artist added: ' || p_name);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

-- Procedure 2: Add a new artwork
CREATE OR REPLACE PROCEDURE proc_add_artwork (
    p_title        IN artwork.title%TYPE,
    p_year         IN artwork.year_created%TYPE,
    p_type         IN artwork.type%TYPE,
    p_base_price   IN artwork.base_price%TYPE,
    p_artist_id    IN artwork.artist_id%TYPE,
    p_category_id  IN artwork.category_id%TYPE
) IS
BEGIN
    INSERT INTO artwork (
        artwork_id, title, year_created,
        type, base_price, artist_id, category_id
    ) VALUES (
        artwork_seq.NEXTVAL, p_title, p_year,
        p_type, p_base_price, p_artist_id, p_category_id
    );
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Artwork added: ' || p_title);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

-- Procedure 3: Register a new buyer
CREATE OR REPLACE PROCEDURE proc_add_buyer (
    p_name     IN buyer.name%TYPE,
    p_contact  IN buyer.contact%TYPE,
    p_email    IN buyer.email%TYPE
) IS
BEGIN
    INSERT INTO buyer (buyer_id, name, contact, email)
    VALUES (buyer_seq.NEXTVAL, p_name, p_contact, p_email);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Buyer registered: ' || p_name);
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: Email already exists - ' || p_email);
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

-- Procedure 4: Place a bid
CREATE OR REPLACE PROCEDURE proc_place_bid (
    p_auction_item_id  IN bid.auction_item_id%TYPE,
    p_buyer_id         IN bid.buyer_id%TYPE,
    p_bid_amount       IN bid.bid_amount%TYPE
) IS
    v_status         auction.status%TYPE;
    v_starting_price auction_item.starting_price%TYPE;
    v_max_bid        bid.bid_amount%TYPE;
BEGIN
    SELECT a.status INTO v_status
    FROM   auction       a
    JOIN   auction_item  ai ON ai.auction_id = a.auction_id
    WHERE  ai.auction_item_id = p_auction_item_id;

    IF v_status = 'Closed' THEN
        DBMS_OUTPUT.PUT_LINE('Error: Auction is closed.');
        RETURN;
    END IF;

    SELECT starting_price INTO v_starting_price
    FROM   auction_item
    WHERE  auction_item_id = p_auction_item_id;

    SELECT NVL(MAX(bid_amount), 0) INTO v_max_bid
    FROM   bid
    WHERE  auction_item_id = p_auction_item_id;

    IF p_bid_amount <= v_starting_price THEN
        DBMS_OUTPUT.PUT_LINE('Error: Bid must exceed starting price of '
                             || v_starting_price);
        RETURN;
    END IF;

    IF p_bid_amount <= v_max_bid THEN
        DBMS_OUTPUT.PUT_LINE('Error: Bid must exceed current highest bid of '
                             || v_max_bid);
        RETURN;
    END IF;

    INSERT INTO bid (
        bid_id, auction_item_id,
        buyer_id, bid_amount, bid_time
    ) VALUES (
        bid_seq.NEXTVAL, p_auction_item_id,
        p_buyer_id, p_bid_amount, SYSTIMESTAMP
    );
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Bid placed successfully: ' || p_bid_amount);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

-- Procedure 5: Process a payment
CREATE OR REPLACE PROCEDURE proc_process_payment (
    p_bid_id       IN payment.bid_id%TYPE,
    p_amount       IN payment.amount%TYPE,
    p_payment_mode IN payment.payment_mode%TYPE
) IS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM   payment
    WHERE  bid_id = p_bid_id;

    IF v_count > 0 THEN
        DBMS_OUTPUT.PUT_LINE('Error: Payment already exists for this bid.');
        RETURN;
    END IF;

    INSERT INTO payment (
        payment_id, bid_id, amount,
        payment_date, payment_mode
    ) VALUES (
        payment_seq.NEXTVAL, p_bid_id, p_amount,
        SYSDATE, p_payment_mode
    );
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Payment processed successfully: ' || p_amount);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

-- Procedure 6: Close an auction
CREATE OR REPLACE PROCEDURE proc_close_auction (
    p_auction_id IN auction.auction_id%TYPE
) IS
    v_status auction.status%TYPE;
BEGIN
    SELECT status INTO v_status
    FROM   auction
    WHERE  auction_id = p_auction_id;

    IF v_status = 'Closed' THEN
        DBMS_OUTPUT.PUT_LINE('Auction is already closed.');
        RETURN;
    END IF;

    UPDATE auction
    SET    status = 'Closed'
    WHERE  auction_id = p_auction_id;
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Auction ' || p_auction_id || ' closed successfully.');
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Error: Auction not found.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

-- Verify procedures created
SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_type = 'PROCEDURE'
ORDER BY object_name;


SET DEFINE OFF

-- ============================================
-- PHASE 5C: FUNCTIONS
-- ============================================

-- Function 1: Get highest bid for an auction item
CREATE OR REPLACE FUNCTION fn_get_highest_bid (
    p_auction_item_id IN bid.auction_item_id%TYPE
) RETURN NUMBER IS
    v_highest_bid NUMBER;
BEGIN
    SELECT NVL(MAX(bid_amount), 0)
    INTO   v_highest_bid
    FROM   bid
    WHERE  auction_item_id = p_auction_item_id;
    RETURN v_highest_bid;
EXCEPTION
    WHEN OTHERS THEN
        RETURN 0;
END;
/

-- Function 2: Get total spent by a buyer
CREATE OR REPLACE FUNCTION fn_get_buyer_total (
    p_buyer_id IN buyer.buyer_id%TYPE
) RETURN NUMBER IS
    v_total NUMBER;
BEGIN
    SELECT NVL(SUM(p.amount), 0)
    INTO   v_total
    FROM   payment  p
    JOIN   bid      b ON b.bid_id    = p.bid_id
    WHERE  b.buyer_id = p_buyer_id;
    RETURN v_total;
EXCEPTION
    WHEN OTHERS THEN
        RETURN 0;
END;
/

-- Function 3: Get total artworks by an artist
CREATE OR REPLACE FUNCTION fn_get_artist_artwork_count (
    p_artist_id IN artist.artist_id%TYPE
) RETURN NUMBER IS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO   v_count
    FROM   artwork
    WHERE  artist_id = p_artist_id;
    RETURN v_count;
EXCEPTION
    WHEN OTHERS THEN
        RETURN 0;
END;
/

-- Function 4: Get auction status
CREATE OR REPLACE FUNCTION fn_get_auction_status (
    p_auction_id IN auction.auction_id%TYPE
) RETURN VARCHAR2 IS
    v_status VARCHAR2(20);
BEGIN
    SELECT status
    INTO   v_status
    FROM   auction
    WHERE  auction_id = p_auction_id;
    RETURN v_status;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'NOT FOUND';
    WHEN OTHERS THEN
        RETURN 'ERROR';
END;
/

-- Function 5: Get current owner of artwork
CREATE OR REPLACE FUNCTION fn_get_current_owner (
    p_artwork_id IN artwork.artwork_id%TYPE
) RETURN VARCHAR2 IS
    v_owner VARCHAR2(100);
BEGIN
    SELECT owner_name
    INTO   v_owner
    FROM   ownership
    WHERE  artwork_id        = p_artwork_id
    AND    ownership_end_date = DATE '2099-12-31';
    RETURN v_owner;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'No current owner';
    WHEN OTHERS THEN
        RETURN 'ERROR';
END;
/

-- Verify functions created
SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_type = 'FUNCTION'
ORDER BY object_name;



SET DEFINE OFF

-- ============================================
-- PHASE 5D: TEST PROCEDURES AND FUNCTIONS
-- Run each one separately
-- ============================================

-- Enable DBMS output to see results
-- (Click DBMS Output tab at bottom to see results)

-- Test Procedure 1: Add new artist
EXEC proc_add_artist('Subodh Gupta', 'India', 1964);

-- Test Procedure 2: Add new artwork
EXEC proc_add_artwork('Steel Buckets', 2000, 'Sculpture', 2000000, 21, 2);

-- Test Procedure 3: Add new buyer
EXEC proc_add_buyer('Ratan Tata', '9000000001', 'ratan.tata@artmail.com');

-- Test Procedure 4: Place a bid (on active auction item 19)
EXEC proc_place_bid(19, 21, 3100000);

-- Test Procedure 5: Process payment for bid
EXEC proc_process_payment(21, 3100000, 'Cheque');

-- Test Procedure 6: Close an auction
EXEC proc_close_auction(11);

-- Test Function 1: Get highest bid for auction item 1
SELECT fn_get_highest_bid(1)          AS highest_bid     FROM dual;

-- Test Function 2: Get total spent by buyer 1
SELECT fn_get_buyer_total(1)          AS total_spent      FROM dual;

-- Test Function 3: Get artwork count for artist 1
SELECT fn_get_artist_artwork_count(1) AS artwork_count    FROM dual;

-- Test Function 4: Get auction status
SELECT fn_get_auction_status(1)       AS auction_status   FROM dual;

-- Test Function 5: Get current owner of artwork 1
SELECT fn_get_current_owner(1)        AS current_owner    FROM dual;


SET DEFINE OFF

-- ============================================
-- PHASE 6A: PACKAGE
-- Groups all procedures and functions together
-- ============================================

CREATE OR REPLACE PACKAGE pkg_art_gallery AS

    -- Procedures
    PROCEDURE proc_add_artist (
        p_name       IN artist.name%TYPE,
        p_country    IN artist.country%TYPE,
        p_birth_year IN artist.birth_year%TYPE
    );

    PROCEDURE proc_add_artwork (
        p_title       IN artwork.title%TYPE,
        p_year        IN artwork.year_created%TYPE,
        p_type        IN artwork.type%TYPE,
        p_base_price  IN artwork.base_price%TYPE,
        p_artist_id   IN artwork.artist_id%TYPE,
        p_category_id IN artwork.category_id%TYPE
    );

    PROCEDURE proc_add_buyer (
        p_name    IN buyer.name%TYPE,
        p_contact IN buyer.contact%TYPE,
        p_email   IN buyer.email%TYPE
    );

    PROCEDURE proc_place_bid (
        p_auction_item_id IN bid.auction_item_id%TYPE,
        p_buyer_id        IN bid.buyer_id%TYPE,
        p_bid_amount      IN bid.bid_amount%TYPE
    );

    PROCEDURE proc_process_payment (
        p_bid_id       IN payment.bid_id%TYPE,
        p_amount       IN payment.amount%TYPE,
        p_payment_mode IN payment.payment_mode%TYPE
    );

    PROCEDURE proc_close_auction (
        p_auction_id IN auction.auction_id%TYPE
    );

    -- Functions
    FUNCTION fn_get_highest_bid (
        p_auction_item_id IN bid.auction_item_id%TYPE
    ) RETURN NUMBER;

    FUNCTION fn_get_buyer_total (
        p_buyer_id IN buyer.buyer_id%TYPE
    ) RETURN NUMBER;

    FUNCTION fn_get_artist_artwork_count (
        p_artist_id IN artist.artist_id%TYPE
    ) RETURN NUMBER;

    FUNCTION fn_get_auction_status (
        p_auction_id IN auction.auction_id%TYPE
    ) RETURN VARCHAR2;

    FUNCTION fn_get_current_owner (
        p_artwork_id IN artwork.artwork_id%TYPE
    ) RETURN VARCHAR2;

END pkg_art_gallery;
/


-- ============================================
-- PHASE 6B: PACKAGE BODY
-- ============================================

CREATE OR REPLACE PACKAGE BODY pkg_art_gallery AS

    -- Procedure 1: Add artist
    PROCEDURE proc_add_artist (
        p_name       IN artist.name%TYPE,
        p_country    IN artist.country%TYPE,
        p_birth_year IN artist.birth_year%TYPE
    ) IS
    BEGIN
        INSERT INTO artist (artist_id, name, country, birth_year)
        VALUES (artist_seq.NEXTVAL, p_name, p_country, p_birth_year);
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Artist added: ' || p_name);
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('Error adding artist: ' || SQLERRM);
    END proc_add_artist;

    -- Procedure 2: Add artwork
    PROCEDURE proc_add_artwork (
        p_title       IN artwork.title%TYPE,
        p_year        IN artwork.year_created%TYPE,
        p_type        IN artwork.type%TYPE,
        p_base_price  IN artwork.base_price%TYPE,
        p_artist_id   IN artwork.artist_id%TYPE,
        p_category_id IN artwork.category_id%TYPE
    ) IS
    BEGIN
        INSERT INTO artwork (
            artwork_id, title, year_created,
            type, base_price, artist_id, category_id
        ) VALUES (
            artwork_seq.NEXTVAL, p_title, p_year,
            p_type, p_base_price, p_artist_id, p_category_id
        );
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Artwork added: ' || p_title);
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('Error adding artwork: ' || SQLERRM);
    END proc_add_artwork;

    -- Procedure 3: Add buyer
    PROCEDURE proc_add_buyer (
        p_name    IN buyer.name%TYPE,
        p_contact IN buyer.contact%TYPE,
        p_email   IN buyer.email%TYPE
    ) IS
    BEGIN
        INSERT INTO buyer (buyer_id, name, contact, email)
        VALUES (buyer_seq.NEXTVAL, p_name, p_contact, p_email);
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Buyer registered: ' || p_name);
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('Error: Email already exists - ' || p_email);
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('Error adding buyer: ' || SQLERRM);
    END proc_add_buyer;

    -- Procedure 4: Place bid
    PROCEDURE proc_place_bid (
        p_auction_item_id IN bid.auction_item_id%TYPE,
        p_buyer_id        IN bid.buyer_id%TYPE,
        p_bid_amount      IN bid.bid_amount%TYPE
    ) IS
        v_status         auction.status%TYPE;
        v_starting_price auction_item.starting_price%TYPE;
        v_max_bid        bid.bid_amount%TYPE;
    BEGIN
        SELECT a.status INTO v_status
        FROM   auction       a
        JOIN   auction_item  ai ON ai.auction_id = a.auction_id
        WHERE  ai.auction_item_id = p_auction_item_id;

        IF v_status = 'Closed' THEN
            DBMS_OUTPUT.PUT_LINE('Error: Auction is already closed.');
            RETURN;
        END IF;

        SELECT starting_price INTO v_starting_price
        FROM   auction_item
        WHERE  auction_item_id = p_auction_item_id;

        SELECT NVL(MAX(bid_amount), 0) INTO v_max_bid
        FROM   bid
        WHERE  auction_item_id = p_auction_item_id;

        IF p_bid_amount <= v_starting_price THEN
            DBMS_OUTPUT.PUT_LINE('Error: Bid must exceed starting price of '
                                 || v_starting_price);
            RETURN;
        END IF;

        IF p_bid_amount <= v_max_bid THEN
            DBMS_OUTPUT.PUT_LINE('Error: Bid must exceed current highest bid of '
                                 || v_max_bid);
            RETURN;
        END IF;

        INSERT INTO bid (
            bid_id, auction_item_id,
            buyer_id, bid_amount, bid_time
        ) VALUES (
            bid_seq.NEXTVAL, p_auction_item_id,
            p_buyer_id, p_bid_amount, SYSTIMESTAMP
        );
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Bid placed successfully: ' || p_bid_amount);
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('Error placing bid: ' || SQLERRM);
    END proc_place_bid;

    -- Procedure 5: Process payment
    PROCEDURE proc_process_payment (
        p_bid_id       IN payment.bid_id%TYPE,
        p_amount       IN payment.amount%TYPE,
        p_payment_mode IN payment.payment_mode%TYPE
    ) IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count
        FROM   payment
        WHERE  bid_id = p_bid_id;

        IF v_count > 0 THEN
            DBMS_OUTPUT.PUT_LINE('Error: Payment already exists for this bid.');
            RETURN;
        END IF;

        INSERT INTO payment (
            payment_id, bid_id, amount,
            payment_date, payment_mode
        ) VALUES (
            payment_seq.NEXTVAL, p_bid_id,
            p_amount, SYSDATE, p_payment_mode
        );
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Payment processed: ' || p_amount);
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('Error processing payment: ' || SQLERRM);
    END proc_process_payment;

    -- Procedure 6: Close auction
    PROCEDURE proc_close_auction (
        p_auction_id IN auction.auction_id%TYPE
    ) IS
        v_status auction.status%TYPE;
    BEGIN
        SELECT status INTO v_status
        FROM   auction
        WHERE  auction_id = p_auction_id;

        IF v_status = 'Closed' THEN
            DBMS_OUTPUT.PUT_LINE('Auction is already closed.');
            RETURN;
        END IF;

        UPDATE auction
        SET    status = 'Closed'
        WHERE  auction_id = p_auction_id;
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Auction ' || p_auction_id
                             || ' closed successfully.');
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('Error: Auction not found.');
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('Error closing auction: ' || SQLERRM);
    END proc_close_auction;

    -- Function 1: Get highest bid
    FUNCTION fn_get_highest_bid (
        p_auction_item_id IN bid.auction_item_id%TYPE
    ) RETURN NUMBER IS
        v_highest NUMBER;
    BEGIN
        SELECT NVL(MAX(bid_amount), 0)
        INTO   v_highest
        FROM   bid
        WHERE  auction_item_id = p_auction_item_id;
        RETURN v_highest;
    EXCEPTION
        WHEN OTHERS THEN
            RETURN 0;
    END fn_get_highest_bid;

    -- Function 2: Get buyer total
    FUNCTION fn_get_buyer_total (
        p_buyer_id IN buyer.buyer_id%TYPE
    ) RETURN NUMBER IS
        v_total NUMBER;
    BEGIN
        SELECT NVL(SUM(p.amount), 0)
        INTO   v_total
        FROM   payment  p
        JOIN   bid      b ON b.bid_id = p.bid_id
        WHERE  b.buyer_id = p_buyer_id;
        RETURN v_total;
    EXCEPTION
        WHEN OTHERS THEN
            RETURN 0;
    END fn_get_buyer_total;

    -- Function 3: Get artist artwork count
    FUNCTION fn_get_artist_artwork_count (
        p_artist_id IN artist.artist_id%TYPE
    ) RETURN NUMBER IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*)
        INTO   v_count
        FROM   artwork
        WHERE  artist_id = p_artist_id;
        RETURN v_count;
    EXCEPTION
        WHEN OTHERS THEN
            RETURN 0;
    END fn_get_artist_artwork_count;

    -- Function 4: Get auction status
    FUNCTION fn_get_auction_status (
        p_auction_id IN auction.auction_id%TYPE
    ) RETURN VARCHAR2 IS
        v_status VARCHAR2(20);
    BEGIN
        SELECT status
        INTO   v_status
        FROM   auction
        WHERE  auction_id = p_auction_id;
        RETURN v_status;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN 'NOT FOUND';
        WHEN OTHERS THEN
            RETURN 'ERROR';
    END fn_get_auction_status;

    -- Function 5: Get current owner
    FUNCTION fn_get_current_owner (
        p_artwork_id IN artwork.artwork_id%TYPE
    ) RETURN VARCHAR2 IS
        v_owner VARCHAR2(100);
    BEGIN
        SELECT owner_name
        INTO   v_owner
        FROM   ownership
        WHERE  artwork_id         = p_artwork_id
        AND    ownership_end_date = DATE '2099-12-31';
        RETURN v_owner;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN 'No current owner';
        WHEN OTHERS THEN
            RETURN 'ERROR';
    END fn_get_current_owner;

END pkg_art_gallery;
/

-- Verify package created successfully
SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_name = 'PKG_ART_GALLERY'
ORDER BY object_type;



SET DEFINE OFF

-- ============================================
-- PHASE 6C: FINAL DASHBOARD QUERY
-- Joins all 12 tables in one master report
-- ============================================

SELECT
    ar.name             AS artist_name,
    ar.country          AS artist_country,
    aw.title            AS artwork_title,
    aw.year_created,
    aw.type             AS artwork_type,
    aw.base_price,
    c.category_name,
    g.name              AS gallery_name,
    g.location          AS gallery_location,
    e.title             AS exhibition_title,
    e.start_date        AS exhibition_start,
    e.end_date          AS exhibition_end,
    a.auction_id,
    a.status            AS auction_status,
    s.name              AS auctioneer,
    ai.starting_price,
    b.bid_amount        AS winning_bid,
    bu.name             AS buyer_name,
    bu.email            AS buyer_email,
    p.amount            AS payment_amount,
    p.payment_mode,
    p.payment_date,
    o.owner_name        AS current_owner
FROM   artist        ar
JOIN   artwork       aw ON aw.artist_id       = ar.artist_id
JOIN   category      c  ON c.category_id      = aw.category_id
JOIN   auction_item  ai ON ai.artwork_id      = aw.artwork_id
JOIN   auction       a  ON a.auction_id       = ai.auction_id
JOIN   staff         s  ON s.staff_id         = a.staff_id
JOIN   bid           b  ON b.auction_item_id  = ai.auction_item_id
JOIN   payment       p  ON p.bid_id           = b.bid_id
JOIN   buyer         bu ON bu.buyer_id        = b.buyer_id
JOIN   ownership     o  ON o.artwork_id       = aw.artwork_id
LEFT JOIN exhibition e  ON e.gallery_id       = a.staff_id
LEFT JOIN gallery    g  ON g.gallery_id       = e.gallery_id
WHERE  o.ownership_end_date = DATE '2099-12-31'
ORDER BY ar.name, aw.title;



SET DEFINE OFF

-- ============================================
-- PHASE 6D: EDGE CASE TESTING
-- ============================================

-- Test 1: Try adding duplicate buyer email (should fail)
EXEC pkg_art_gallery.proc_add_buyer(
    'Test Buyer', '9000000099', 'aditya.birla@artmail.com'
);

-- Test 2: Try bidding on closed auction (should fail)
EXEC pkg_art_gallery.proc_place_bid(1, 5, 9999999);

-- Test 3: Try bid lower than starting price (should fail)
EXEC pkg_art_gallery.proc_place_bid(19, 3, 100);

-- Test 4: Try processing duplicate payment (should fail)
EXEC pkg_art_gallery.proc_process_payment(3, 1800000, 'Cash');

-- Test 5: Try closing already closed auction (should warn)
EXEC pkg_art_gallery.proc_close_auction(1);

-- Test 6: Valid new artist add (should succeed)
EXEC pkg_art_gallery.proc_add_artist('Anish Kapoor', 'India', 1954);

-- Test 7: Valid new bid on active auction (should succeed)
EXEC pkg_art_gallery.proc_place_bid(19, 4, 3200000);

-- Test 8: Use all functions via package
SELECT
    pkg_art_gallery.fn_get_highest_bid(1)           AS highest_bid_item1,
    pkg_art_gallery.fn_get_buyer_total(1)            AS buyer1_total_spent,
    pkg_art_gallery.fn_get_artist_artwork_count(1)   AS artist1_artworks,
    pkg_art_gallery.fn_get_auction_status(1)         AS auction1_status,
    pkg_art_gallery.fn_get_current_owner(1)          AS artwork1_owner
FROM dual;




SET DEFINE OFF

-- ============================================
-- PHASE 6E: FINAL VERIFICATION
-- Complete project summary
-- ============================================

-- 1. Table row counts
SELECT 'artist'        AS table_name, COUNT(*) AS rows FROM artist        UNION ALL
SELECT 'category',                    COUNT(*)         FROM category       UNION ALL
SELECT 'gallery',                     COUNT(*)         FROM gallery        UNION ALL
SELECT 'staff',                       COUNT(*)         FROM staff          UNION ALL
SELECT 'artwork',                     COUNT(*)         FROM artwork        UNION ALL
SELECT 'exhibition',                  COUNT(*)         FROM exhibition     UNION ALL
SELECT 'auction',                     COUNT(*)         FROM auction        UNION ALL
SELECT 'auction_item',                COUNT(*)         FROM auction_item   UNION ALL
SELECT 'buyer',                       COUNT(*)         FROM buyer          UNION ALL
SELECT 'bid',                         COUNT(*)         FROM bid            UNION ALL
SELECT 'payment',                     COUNT(*)         FROM payment        UNION ALL
SELECT 'ownership',                   COUNT(*)         FROM ownership;

-- 2. All triggers status
SELECT trigger_name, table_name, status
FROM   user_triggers
ORDER BY table_name;

-- 3. All sequences status
SELECT sequence_name, last_number
FROM   user_sequences
ORDER BY sequence_name;

-- 4. All views
SELECT view_name
FROM   user_views
ORDER BY view_name;

-- 5. All procedures and functions
SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_type IN ('PROCEDURE', 'FUNCTION', 'PACKAGE', 'PACKAGE BODY')
ORDER BY object_type, object_name;