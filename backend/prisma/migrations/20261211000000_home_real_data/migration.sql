-- Home shows real data (D083): the last 4 digits of a bank account, and the WhatsApp Business number.
ALTER TABLE "accounts" ADD COLUMN "lastFour" TEXT;
ALTER TABLE "workspaces" ADD COLUMN "whatsappBusinessNumber" TEXT;
