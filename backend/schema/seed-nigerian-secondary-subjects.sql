-- Optional catalogue for the fictional Lumen Heights sandbox only.
-- Based on the 2025 NERDC revised JSS/SS offerings and the 2024 Federal
-- Ministry of Education senior-secondary policy (including legacy subjects).
-- This is a catalogue, NOT a claim that every entry is currently examinable,
-- compulsory, or appropriate for every class. No offerings, assignments,
-- student choices, teaching hours or timetables are created by this script.
-- Existing names, codes, IDs, categories and active status are never changed.
-- The two existing aliases Mathematics (General Mathematics) and Digital
-- Technology (Digital Technologies) are intentionally reused rather than
-- duplicated. Re-running this script is safe.
DO $$
DECLARE
    tenant_id uuid := 'a1000000-0000-4000-8000-000000000001';
    item record;
    existing_id uuid;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM tenants WHERE "Id" = tenant_id AND "Slug" = 'lumen-heights' AND "IsActive") THEN
        RAISE EXCEPTION 'Expected active Lumen Heights sandbox tenant not found';
    END IF;

    FOR item IN SELECT * FROM (VALUES
        ('English Studies', 'ENG-STUD', 'Core'),
        ('Intermediate Science', 'INT-SCI', 'Core'),
        ('Basic Science and Technology', 'BST', 'Core'),
        ('Basic Technology', 'BASIC-TECH', 'Elective'),
        ('Home Economics', 'HOME-ECON', 'Elective'),
        ('Security Education', 'SEC-EDU', 'Elective'),
        ('Physical and Health Education', 'PHE', 'Core'),
        ('Nigerian History', 'NIG-HIST', 'Core'),
        ('Social and Citizenship Studies', 'SCS', 'Core'),
        ('Cultural and Creative Arts', 'CCA', 'Core'),
        ('Business Studies', 'BUS-STUD', 'Core'),
        ('Citizenship and Heritage Studies', 'CHS', 'Core'),
        ('Pre-Vocational Studies', 'PVS', 'Elective'),
        ('Religion and National Values', 'RNV', 'Elective'),
        ('Social Studies', 'SOC-STUD', 'Elective'),
        ('Civic Education', 'CIVIC', 'Elective'),
        ('Christian Religious Studies', 'CRS', 'Elective'),
        ('Islamic Studies', 'IS', 'Elective'),
        ('Nigerian Languages', 'NIG-LANG', 'Elective'),
        ('Hausa Language', 'HAUSA', 'Elective'),
        ('Igbo Language', 'IGBO', 'Elective'),
        ('Yoruba Language', 'YORUBA', 'Elective'),
        ('Edo Language', 'EDO', 'Elective'),
        ('Efik Language', 'EFIK', 'Elective'),
        ('Ibibio Language', 'IBIBIO', 'Elective'),
        ('French', 'FRENCH', 'Elective'),
        ('Arabic', 'ARABIC', 'Elective'),
        ('Biology', 'BIO', 'Elective'),
        ('Chemistry', 'CHEM', 'Elective'),
        ('Physics', 'PHY', 'Elective'),
        ('Agriculture', 'AGRIC', 'Elective'),
        ('Further Mathematics', 'FUR-MATH', 'Elective'),
        ('Physical Education', 'PE', 'Elective'),
        ('Health Education', 'HEALTH', 'Elective'),
        ('Foods and Nutrition', 'FOOD-NUT', 'Elective'),
        ('Geography', 'GEO', 'Elective'),
        ('Technical Drawing', 'TECH-DRAW', 'Elective'),
        ('Government', 'GOVT', 'Elective'),
        ('Visual Arts', 'ART', 'Elective'),
        ('Music', 'MUSIC', 'Elective'),
        ('Literature in English', 'LIT-ENG', 'Elective'),
        ('Home Management', 'HOME-MGT', 'Elective'),
        ('Catering Craft', 'CATERING', 'Vocational'),
        ('Accounting', 'ACCOUNT', 'Elective'),
        ('Commerce', 'COMM', 'Elective'),
        ('Marketing', 'MARKET', 'Elective'),
        ('Economics', 'ECON', 'Elective'),
        ('Solar Photovoltaic Installation and Maintenance', 'SOLAR-PV', 'Vocational'),
        ('Fashion Design and Garment Making', 'FASHION', 'Vocational'),
        ('Livestock Farming', 'LIVESTOCK', 'Vocational'),
        ('Beauty and Cosmetology', 'BEAUTY', 'Vocational'),
        ('Computer Hardware and GSM Repairs', 'COMP-GSM', 'Vocational'),
        ('Horticulture and Crop Production', 'HORT-CROP', 'Vocational'),
        ('Computer Studies', 'COMP-STUD', 'Elective'),
        ('General Metal Work', 'METAL', 'Elective'),
        ('Basic Electricity', 'BASIC-ELEC', 'Elective'),
        ('Electronics', 'ELECTRON', 'Elective'),
        ('Auto Mechanics', 'AUTO-MECH', 'Elective'),
        ('Building Construction', 'BUILD', 'Elective'),
        ('Woodwork', 'WOODWORK', 'Elective'),
        ('Store Management', 'STORE-MGT', 'Elective'),
        ('Office Practice', 'OFFICE', 'Elective'),
        ('Insurance', 'INSURANCE', 'Elective'),
        ('Auto Body Repair and Spray Painting', 'AUTO-BODY', 'Vocational'),
        ('Auto Electrical Work', 'AUTO-ELEC', 'Vocational'),
        ('Auto Mechanical Work', 'AUTO-WORK', 'Vocational'),
        ('Auto Parts Merchandising', 'AUTO-PARTS', 'Vocational'),
        ('Air Conditioning and Refrigeration', 'AIR-REFRIG', 'Vocational'),
        ('Welding and Fabrication', 'WELD', 'Vocational'),
        ('Engineering Craft Practice', 'ENG-CRAFT', 'Vocational'),
        ('Electrical Installation and Maintenance Work', 'ELEC-INST', 'Vocational'),
        ('Radio, TV and Electronic Servicing', 'RTV', 'Vocational'),
        ('Block Laying, Brick Laying and Concrete Work', 'BLOCK', 'Vocational'),
        ('Painting and Decorating', 'PAINT', 'Vocational'),
        ('Plumbing and Pipefitting', 'PLUMB', 'Vocational'),
        ('Machine Woodworking', 'MACHINE-WOOD', 'Vocational'),
        ('Carpentry and Joinery', 'CARPENTRY', 'Vocational'),
        ('Furniture Making', 'FURNITURE', 'Vocational'),
        ('Upholstery', 'UPHOLSTERY', 'Vocational'),
        ('Catering Craft Practice', 'CATER-PRACT', 'Vocational'),
        ('Garment Making', 'GARMENT', 'Vocational'),
        ('Clothing and Textile', 'TEXTILE', 'Vocational'),
        ('Dyeing and Bleaching', 'DYE', 'Vocational'),
        ('Printing Craft Practice', 'PRINT', 'Vocational'),
        ('Cosmetology', 'COSMET', 'Vocational'),
        ('Photography', 'PHOTO', 'Vocational'),
        ('Mining', 'MINING', 'Vocational'),
        ('Tourism', 'TOURISM', 'Vocational'),
        ('Leather Goods Manufacturing and Repair', 'LEATHER', 'Vocational'),
        ('Stenography', 'STENO', 'Vocational'),
        ('Keyboarding', 'KEYBOARD', 'Vocational'),
        ('Data Processing', 'DATA-PROC', 'Vocational'),
        ('Store Keeping', 'STORE', 'Vocational'),
        ('Book Keeping', 'BOOKKEEP', 'Vocational'),
        ('GSM Maintenance and Repairs', 'GSM', 'Vocational'),
        ('Animal Husbandry', 'ANIMAL', 'Vocational'),
        ('Fishery', 'FISHERY', 'Vocational'),
        ('Salesmanship', 'SALES', 'Vocational')
    ) AS catalogue(name, code, category)
    LOOP
        SELECT "Id" INTO existing_id FROM subjects WHERE "TenantId" = tenant_id AND lower("Name") = lower(item.name) LIMIT 1;
        IF existing_id IS NULL THEN
            IF EXISTS (SELECT 1 FROM subjects WHERE "TenantId" = tenant_id AND lower("Code") = lower(item.code)) THEN
                RAISE EXCEPTION 'Subject code % is already used by another subject', item.code;
            END IF;
            INSERT INTO subjects ("Id", "Name", "Code", "Category", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
            VALUES (gen_random_uuid(), item.name, item.code, item.category, TRUE, now(), now(), tenant_id);
        END IF;
    END LOOP;
END $$;
