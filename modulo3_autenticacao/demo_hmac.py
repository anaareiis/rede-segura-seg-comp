import hashlib
import hmac
import secrets


def verificar(mensagem: bytes, tag: bytes, chave: bytes) -> bool:
    tag_calculada = hmac.digest(chave, mensagem, "sha256")
    return hmac.compare_digest(tag_calculada, tag)


def main() -> None:
    chave = secrets.token_bytes(32)
    original = b"pedido=42;valor=100"
    alterada = b"pedido=42;valor=900"
    tag = hmac.digest(chave, original, "sha256")

    integra = verificar(original, tag, chave)
    adulteracao_aceita = verificar(alterada, tag, chave)
    print("== HMAC-SHA256 com chave compartilhada ==")
    print(f"Tag enviada: {tag.hex()}")
    print(f"{original.decode()} + tag enviada: {'ACEITA' if integra else 'REJEITADA'}")
    print(f"{alterada.decode()} + mesma tag: {'ACEITA' if adulteracao_aceita else 'REJEITADA'}")

    hash_original = hashlib.sha256(original).digest()
    hash_recalculado = hashlib.sha256(alterada).digest()
    print("\n== Comparação com SHA-256 sem chave ==")
    print(f"SHA-256 da mensagem original: {hash_original.hex()}")
    print(f"SHA-256 recalculado após a alteração: {hash_recalculado.hex()}")
    aceita_hash = hmac.compare_digest(hashlib.sha256(alterada).digest(), hash_recalculado)
    print(f"Mensagem alterada + hash substituído: {'ACEITA' if aceita_hash else 'REJEITADA'}")

    if not integra or adulteracao_aceita or not aceita_hash or hash_original == hash_recalculado:
        raise SystemExit("Resultado inesperado no experimento de integridade.")


if __name__ == "__main__":
    main()
