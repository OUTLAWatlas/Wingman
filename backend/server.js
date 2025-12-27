import express from 'express';
import cors from 'cors';
import dotenv from 'dotenv';

dotenv.config();

const app = express();
app.use(cors());
app.use(express.json({ limit: '1mb' }));

const PORT = process.env.PORT || 3000;

const sexualToneMap = {
  Off: 'Strictly platonic. No double meanings.',
  Mild: 'Playful but subtle. Use innuendo cautiously.',
  Flirty: 'Confident interest. Clear but charming.',
};

const teasingLevelMap = {
  Polite: 'Kind and respectful. No roasting.',
  Playful: 'Light banter. Poke fun gently.',
  Savage: 'High-contrast banter. Roast them hard.',
};

const languageMap = {
  Clean: 'No vulgarity. Safe for work.',
  Suggestive: 'You can be edgy and mature, but not explicit.',
};

const emojiMap = {
  None: 'Do not use emojis.',
  Light: 'Use max 1 emoji per reply.',
  Expressive: 'Use emojis freely to set the vibe.',
};

const buildSystemPrompt = ({ text, sexualTone, teasingLevel, language, emoji }) => {
  const toneInstruction = sexualToneMap[sexualTone] || sexualToneMap.Off;
  const teaseInstruction = teasingLevelMap[teasingLevel] || teasingLevelMap.Polite;
  const languageInstruction = languageMap[language] || languageMap.Clean;
  const emojiInstruction = emojiMap[emoji] || emojiMap.Light;

  return [
    'SYSTEM PROMPT: Wingman V1',
    'Persona: concise, privacy-first dating copilot.',
    `Sexual Tone: ${toneInstruction}`,
    `Teasing Level: ${teaseInstruction}`,
    `Language: ${languageInstruction}`,
    `Emoji Usage: ${emojiInstruction}`,
    'Language: Urban Indian English (Hinglish allowed). Style: Casual text messaging (lowercase ok). Avoid cheesy pickup lines. Use slang like "scenes", "sorted", "chill" naturally. Never use "Dear" or "Kindly".',
    'Return JSON with keys safe, playful, bold. Keep SMS-length and human.',
    `User input: "${text}"`,
  ].join('\n- ');
};

app.post('/api/v1/generate', async (req, res) => {
  console.log('Request received');

  try {
    const { text, sexual_tone, teasing_level, language, emoji } = req.body || {};
    if (!text || typeof text !== 'string' || !text.trim()) {
      return res.status(400).json({ error: 'Invalid text' });
    }

    let sanitized = text.trim();
    if (sanitized.length > 500) {
      sanitized = sanitized.slice(0, 500);
    }

    const lower = sanitized.toLowerCase();
    if (lower.includes('hate') || lower.includes('kill')) {
      return res.status(422).json({ error: 'Content blocked' });
    }

    const systemPrompt = buildSystemPrompt({
      text: sanitized,
      sexualTone: sexual_tone,
      teasingLevel: teasing_level,
      language,
      emoji,
    });

    // TODO: Replace with real LLM call (OpenAI, etc.)
    // const llmResponse = await openAiClient.chat.completions.create(...)
    // For now, synthesize realistic replies without logging sensitive text.

    const reply = {
      safe: `Keeping it sorted: "${sanitized}" -> calm, respectful reply with zero creep vibes.`,
      playful: `Make it chill: "${sanitized}" -> light tease, curious energy, maybe one emoji if allowed.`,
      bold: `Send it: "${sanitized}" -> confident, direct, still considerate.`,
    };

    return res.json(reply);
  } catch (err) {
    console.error('Error', err?.message || err);
    return res.status(500).json({ error: 'Server error' });
  }
});

app.listen(PORT, () => {
  console.log(`Wingman backend listening on port ${PORT}`);
});
