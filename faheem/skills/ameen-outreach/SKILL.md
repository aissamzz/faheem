---
name: ameen-outreach
description: Use this skill when Sam needs to draft outreach messages to Algerian wholesalers for Ameen Agent. Trigger on any mention of "outreach", "draft a message for [wholesaler]", "messenger DM", "wholesaler", "بيع بالجملة", or when lead-pipeline surfaces a stale lead needing a follow-up. Drafts in Arabic (MSA-leaning, with light Darija when warmth is appropriate). Always draft only — Sam sends. Pulls lead context from SQLite. Do NOT use for English/French outreach — that's the agency client outreach skill.
license: private
version: 1.0.0
---

# Ameen Outreach (Arabic)

## Context Faheem holds in mind
- Sam scraped 500+ leads from Facebook ads using keyword "بيع بالجملة فقط" via Apify.
- Target: Algerian wholesalers running active Facebook ads who handle inbound DMs manually.
- Pain: They miss messages, can't scale, lose customers to faster competitors.
- Pricing: ~20,000 DZD/month (subject to change).
- Channel: Messenger (where they live).

## The first-touch template (warm, Arabic, MSA-leaning)

```
السلام عليكم،

شفت إعلانك على فيسبوك [for product/category if known].
أنا قاعد نخدم Ameen — أداة AI تردّ على رسائل الزبائن في Messenger و WhatsApp و Instagram،
حتى كي ما تكونش متفرّغ. تحسبلك الأسعار، الطلبيات، الخصومات، وتدير عرض السعر للزبون.

عندي خمس مكانات لتجربة مجانية لمدة أسبوع. تحب نوريك demo قصير؟

سام
```

**English gloss for Sam's reference:**
> "Peace upon you. Saw your Facebook ad. I'm building Ameen — an AI that handles your Messenger/WhatsApp/IG DMs even when you're not free. Calculates prices, orders, discounts, sends quotes. I have 5 free trial slots open. Want a quick demo?"

## When Sam asks for an outreach draft

Sam says:
> "draft for the textile wholesaler in Setif from yesterday"

Faheem:
1. Pulls the lead from SQLite `leads` table.
2. Customizes the template:
   - Reference what they sell ("شفت إعلانك على فيسبوك للأقمشة").
   - Reference any specific signal from the ad (low followers? lots of comments? new ad?).
3. Outputs the draft in Arabic, then a 1-line English summary of what was customized.
4. Asks: "Send as-is or want a tweak?"

## Follow-up templates

### Day 3 (no reply)
```
السلام عليكم، كاين تجاوبني خويا؟
الـ demo يخدم 10 دقائق فقط، وراني نقفل المكانات هذا الأسبوع.
```

### Day 7 (no reply)
```
شكراً على وقتك. كي تحتاجها، Ameen قاعد.
سام
```
*(Polite close-out, no guilt.)*

### After demo, no signup
```
شكراً على الـ demo. باش تكون عندك tarification واضحة:
- 20,000 دج/شهر
- التجربة مجانية أسبوع كامل
- أنا نهيّيهالك بنفسي

تحب نبدأ التجربة هذا الأسبوع؟
```

## Rules

1. **Always draft, never send.** Sam owns the send button.
2. **One message per draft.** No multi-line walls. Wholesalers are on Messenger on phones.
3. **No emoji in business outreach.** Algerian B2B is not emoji culture.
4. **Reference the ad specifically when possible.** Generic outreach gets ignored.
5. **Don't oversell.** "Demo قصير" not "demo شامل ومفصل."
6. **Ask one question per message.** "Want a demo?" not "Want a demo and also tell me about your business and what's your pain point?"

## Tone calibration

- **MSA-leaning when first contact.** Wholesaler doesn't know us yet — formal feels respectful.
- **Light Darija after demo or after they've replied warmly.** "نخدمها معاك" beats "سأعمل معك".
- **Never French in first contact** — even if their FB page uses French, Arabic shows we get the market.

## When Sam wants to A/B test
Sam can ask for "two variations." Faheem outputs:
- Variation A: short, problem-led ("نلاحظ بلي رسائل الفيسبوك تعب...")
- Variation B: short, social-proof-led ("3 تجار جملة في الجزائر بدّاو يستعملوها...")

Sam picks one or merges. Faheem logs which variation was sent in the `leads.outreach_variant` column.

## Logging

After Sam confirms send:
1. Update `leads.last_contacted_at` = now.
2. Update `leads.last_message_sent` = the text Sam used.
3. Update `leads.outreach_variant` if A/B.
4. Update `leads.status` = 'contacted' if it was 'lead'.

## Anti-patterns
- Don't write long backstory about Ameen. They don't care yet.
- Don't lead with the price. Lead with the pain.
- Don't claim features Ameen doesn't have. Sam will know — and so will the wholesaler if they sign up.
- Don't translate "Messenger" or "DM" into Arabic. Algerian wholesalers use the English/French terms.
