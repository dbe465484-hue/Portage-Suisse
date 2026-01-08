from PIL import Image, ImageDraw

# Ouvrir le logo original
logo = Image.open('assets/images/logo.png')

# Obtenir les dimensions
width, height = logo.size

# Créer une nouvelle image plus grande avec fond transparent
# Le logo prendra 70% de l'espace (plus visible)
new_size = int(max(width, height) * 1.5)  # 50% plus grand
new_image = Image.new('RGBA', (new_size, new_size), (0, 0, 0, 0))

# Redimensionner le logo à 70% de sa taille
small_logo = logo.resize((int(width * 0.7), int(height * 0.7)), Image.Resampling.LANCZOS)

# Centrer le logo
x = (new_size - small_logo.width) // 2
y = (new_size - small_logo.height) // 2
new_image.paste(small_logo, (x, y), small_logo if small_logo.mode == 'RGBA' else None)

# Sauvegarder
new_image.save('assets/images/logo_small.png')
print("✅ Logo ajusté créé: assets/images/logo_small.png")
print(f"   Taille originale: {width}x{height}")
print(f"   Nouvelle taille canvas: {new_size}x{new_size}")
print(f"   Logo à l'intérieur: {small_logo.width}x{small_logo.height} (70%)")
