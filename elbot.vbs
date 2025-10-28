import makeWASocket, { useSingleFileAuthState, fetchLatestBaileysVersion } from "@adiwajshing/baileys"
import fs from "fs"

const { state, saveState } = useSingleFileAuthState("./auth.json")
const { version } = await fetchLatestBaileysVersion()
const sock = makeWASocket({ auth: state, printQRInTerminal: true, version })

const SOURCE_CHAT = "1234567890-123456@g.us"  // grupo origen
const DEST_CHAT   = "9876543210-987654@g.us"  // grupo destino

sock.ev.on("creds.update", saveState)

sock.ev.on("messages.upsert", async ({ messages }) => {
  for (const msg of messages) {
    if (!msg.message) continue
    const from = msg.key.remoteJid
    if (from !== SOURCE_CHAT) continue

    const texto = msg.message.conversation || msg.message.extendedTextMessage?.text || ""
    const numero = parseFloat(texto.replace(/[^0-9.,-]/g, "").replace(",", "."))

    if (isNaN(numero)) {
      console.log("❌ No se encontró número en:", texto)
      continue
    }

    const nuevo = (numero * 1.25).toFixed(2)
    const textoFinal = texto.replace(numero.toString(), nuevo)

    await sock.sendMessage(DEST_CHAT, { text: `💬 ${textoFinal}` })
    console.log(`Reenviado con +25% → ${nuevo}`)
  }
})
