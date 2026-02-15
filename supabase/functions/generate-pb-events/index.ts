// Generate PB events for a sport using Claude
// Deploy with: supabase functions deploy generate-pb-events
// Add ANTHROPIC_API_KEY to Supabase secrets

import Anthropic from "npm:@anthropic-ai/sdk@0.32.1";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response(null, { status: 204, headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return new Response(JSON.stringify({ error: "Method not allowed" }), {
      status: 405,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }

  try {
    const { sport } = await req.json();
    if (!sport || typeof sport !== "string") {
      return new Response(
        JSON.stringify({ error: "Missing or invalid sport" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const apiKey = Deno.env.get("ANTHROPIC_API_KEY");
    if (!apiKey) {
      return new Response(
        JSON.stringify({ error: "AI service not configured" }),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const anthropic = new Anthropic({ apiKey });

    const prompt = `You are a sports and fitness expert. Generate a list of personal best (PB) events that athletes typically track for the sport: "${sport.trim()}".

Return ONLY a valid JSON array of objects. Each object must have exactly: "name" (string, the event name) and "unit" (string, one of: "time", "kg", "reps", "watts", "score", "cm", "m").

Examples:
- Swimming: [{ "name": "50m Freestyle", "unit": "time" }, { "name": "100m Freestyle", "unit": "time" }]
- Powerlifting: [{ "name": "Back Squat", "unit": "kg" }, { "name": "Deadlift", "unit": "kg" }]
- Running: [{ "name": "5K", "unit": "time" }, { "name": "Marathon", "unit": "time" }]

Include 8-15 relevant events. Use proper units: "time" for races/timed events, "kg" for weight, "reps" for count-based, "watts" for power, "score" for judged events, "cm"/"m" for distance/height where appropriate.

Return ONLY the JSON array, no other text.`;

    const message = await anthropic.messages.create({
      model: "claude-3-5-sonnet-20241022",
      max_tokens: 1024,
      messages: [{ role: "user", content: prompt }],
    });

    const textBlock = message.content?.find((b) => b.type === "text");
    const text = textBlock && "text" in textBlock ? textBlock.text : "";
    if (!text) {
      return new Response(
        JSON.stringify({ error: "No response from AI" }),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Extract JSON array (handle markdown code blocks)
    let jsonStr = text.trim();
    const match = jsonStr.match(/```(?:json)?\s*([\s\S]*?)```/) || jsonStr.match(/\[[\s\S]*\]/);
    if (match) {
      jsonStr = match[1] ? match[1].trim() : match[0];
    }

    const events = JSON.parse(jsonStr);
    if (!Array.isArray(events)) {
      throw new Error("Invalid response format");
    }

    const validated = events
      .filter((e) => e && typeof e.name === "string" && typeof e.unit === "string")
      .map((e, i) => ({
        id: `gen-${i}`,
        name: String(e.name).trim(),
        unit: ["time", "kg", "reps", "watts", "score", "cm", "m"].includes(String(e.unit).toLowerCase())
          ? String(e.unit).toLowerCase()
          : "time",
      }))
      .slice(0, 20);

    return new Response(JSON.stringify({ events: validated }), {
      status: 200,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (err) {
    console.error("generate-pb-events error:", err);
    return new Response(
      JSON.stringify({ error: (err as Error).message }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
