# Rousway

Mis dotfiles de Sway sobre Debian Trixie. Waybar, Foot, Fastfetch y varios scripts que armé para manejar pantallas, temas, wallpapers, audio, teclado, perfiles de energía y actualizaciones.

Esto es **mi** escritorio. No es un proyecto que quiera hacer popular, ni un instalador, ni algo pensado para que lo use medio mundo. Lo publico por dos razones concretas:

- Para tenerlo a mano yo mismo cuando formatee, cambie de máquina, o quiera volver a algo que ya tenía andando.
- Por si a alguien le sirve de referencia para replicar mi escritorio o armarse algo parecido con Sway.

No hay `install.sh` ni soporte. Es lo que es: mi configuración, publicada por si a alguien le sirve.

---

## Contenido

~~~
rousway/
├── README.md
├── .gitignore
├── config/
│   ├── fastfetch/
│   │   └── config.jsonc
│   ├── foot/
│   │   └── foot.ini
│   ├── sway/
│   │   ├── config
│   │   ├── keyboard.conf
│   │   └── scripts/
│   │       ├── keyboard-layout-menu.sh
│   │       ├── power-profile-menu.fish
│   │       ├── power-profile-menu.sh
│   │       └── restore-wallpaper.sh
│   └── waybar/
│       ├── config
│       ├── config.jsonc
│       ├── style.css
│       └── scripts/
│           └── nowplaying.sh
├── docs/
│   └── instalacion.txt
└── scripts/
    ├── rousway-audiocontrol
    ├── rousway-calendar
    ├── rousway-display
    ├── rousway-keyboard
    ├── rousway-launcher
    ├── rousway-perfiles
    ├── rousway-player
    ├── rousway-theme
    ├── rousway-wallpaper
    └── rousway-wallpaper-restore
~~~

Los backups (`*.bak`, `*.bak-*`, `*.bak.*`) y `__pycache__/` están fuera del repo por el `.gitignore`.

---

## Qué hay en cada carpeta

**`config/fastfetch/`** — `config.jsonc` de Fastfetch. Es lo que sale cuando abro la terminal o cuando arranca Sway: logo de Debian con el resumen del sistema.

**`config/foot/`** — `foot.ini`. Config del terminal Foot: fuente, colores, tamaño, padding.

**`config/sway/`** — El corazón del asunto.

- `config`: archivo principal. Atajos, monitores, barra, wallpaper, reglas de ventanas, `exec` de inicio.
- `keyboard.conf`: lo de teclado (layout, repeat). Se incluye desde el `config`.
- `scripts/`: menús que llamo desde atajos. Cambio de layout, perfil de energía, restaurar wallpaper.

**`config/waybar/`** — La barra.

- `config` / `config.jsonc`: módulos y sus comandos.
- `style.css`: cómo se ve.
- `scripts/nowplaying.sh`: la canción que está sonando (usa `playerctl`).

**`docs/instalacion.txt`** — La guía que escribí para mí la primera vez que instalé esto. Es la versión cruda del proceso que está explicado abajo en este README. La dejo ahí por si querés ver el orden original de los comandos.

**`scripts/`** — Los scripts propios, pensados para `/usr/local/bin` (o `~/.local/bin`). Son los que llamo desde Sway o Waybar:

- `rousway-display` — pantallas.
- `rousway-keyboard` — layout de teclado.
- `rousway-audiocontrol` — volumen y dispositivos.
- `rousway-calendar` — calendario rápido.
- `rousway-launcher` — lanzador de aplicaciones.
- `rousway-theme` — tema GTK / iconos.
- `rousway-wallpaper` / `rousway-wallpaper-restore` — wallpaper.
- `rousway-player` — reproducción.
- `rousway-perfiles` — perfiles de energía.

Antes de ejecutar cualquiera, abrilo y mirá qué hace. Algunos usan `sudo`, otros tocan archivos de config, otros cambian cosas del sistema. Están hechos para mi máquina.

---

# Instalación desde cero (Debian Trixie minimal + Sway)

Esta parte es la más importante si querés replicar el entorno. La escribí mientras instalaba por primera vez, así que está en el orden real de los pasos y con los problemas que me fui encontrando.

## 1. Instalar `sudo` desde `root`

En una Debian minimal recién instalada no tenés `sudo`. Te logueás como `root`:

~~~bash
su -
~~~

Una vez dentro, instalás `sudo`:

~~~bash
apt install sudo
~~~

Te agregás al grupo `sudo`:

~~~bash
usermod -aG sudo $USER
~~~

Reiniciás para que tome efecto:

~~~bash
reboot
~~~

Después de esto ya podés usar `sudo` como usuario normal.

## 2. Instalar Sway y los programas base

~~~bash
sudo apt update
sudo apt install sway foot firefox-esr xwayland fastfetch brightnessctl thunar
~~~

- `sway`: el compositor (window manager).
- `foot`: el terminal.
- `firefox-esr`: navegador.
- `xwayland`: para correr apps que todavía son X11.
- `fastfetch`: el "neofetch" que muestra el sistema en la terminal.
- `brightnessctl`: para controlar el brillo de la pantalla.
- `thunar`: gestor de archivos gráfico.

## 3. Audio (PipeWire)

~~~bash
sudo apt install pipewire pipewire-pulse wireplumber pavucontrol
~~~

Habilitás los servicios de audio para tu usuario:

~~~bash
systemctl --user --now enable pipewire pipewire-pulse wireplumber
~~~

- `pipewire`: el servidor de audio nuevo.
- `pipewire-pulse`: compatibilidad con PulseAudio.
- `wireplumber`: el gestor de sesiones (session manager).
- `pavucontrol`: control de volumen gráfico.

## 4. Red (NetworkManager)

Dejé de usar el WiFi que quedaba guardado por el instalador de Debian y pasé a NetworkManager, porque es más cómodo y funciona mejor con Sway.

~~~bash
sudo apt install network-manager
~~~

**Ojo con esto:** en la instalación de Debian, el WiFi que configuraste queda guardado en `/etc/network/interfaces`. Si lo dejás así, NetworkManager no va a agarrar la red. Tenés que comentar o borrar esas líneas.

Abrís el archivo:

~~~bash
sudo nano /etc/network/interfaces
~~~

Y tiene que quedar **exactamente** así (sin las líneas de `auto wlan0` / `iface wlan0` ni similares):

~~~
# This file describes the network interfaces available on your system
# and how to activate them. For more information, see interfaces(5).

source /etc/network/interfaces.d/*

# The loopback network interface
auto lo
iface lo inet loopback
~~~

Guardás y activás NetworkManager:

~~~bash
sudo systemctl enable --now NetworkManager
~~~

Reiniciás:

~~~bash
reboot
~~~

Una vez dentro, te conectás al WiFi desde la terminal con:

~~~bash
nmtui
~~~

Es una interfaz de texto, elegís tu red, ponés la contraseña y listo. No hace falta `network-manager-applet` ni nada gráfico.

**Importante:** cuando editás `/etc/network/interfaces` y antes de activar NetworkManager, te quedás sin WiFi hasta que hagas el `reboot` y te conectes con `nmtui`. Es normal.

## 5. Dependencias para la shell, Waybar y scripts

~~~bash
sudo apt install curl git waybar nwg-look grim slurp python3-gi python3-gi-cairo gir1.2-gtk-4.0 cava playerctl
~~~

- `curl`: para bajar fuentes y cosas por HTTP.
- `git`: para clonar repos.
- `waybar`: la barra.
- `nwg-look`: para configurar el tema GTK.
- `grim`: capturas de pantalla (Wayland).
- `slurp`: selección de región para las capturas.
- `python3-gi`, `python3-gi-cairo`, `gir1.2-gtk-4.0`: dependencias de Python + GTK, las necesitan algunos scripts.
- `cava`: el visualizador de audio que uso en Waybar.
- `playerctl`: para controlar reproducción (lo usa `nowplaying.sh`).

## 6. Fuentes: Nerd Font Symbols

Sin esto Waybar te va a mostrar cuadraditos en vez de iconos.

~~~bash
mkdir -p ~/.local/share/fonts
cd ~/.local/share/fonts
curl -LO https://github.com/ryanoasis/nerd-fonts/releases/latest/download/NerdFontsSymbolsOnly.tar.xz
tar -xf NerdFontsSymbolsOnly.tar.xz
rm NerdFontsSymbolsOnly.tar.xz
fc-cache -fv
fc-list | grep -i "Symbols Nerd Font"
~~~

Lo que hace:

1. Crea la carpeta de fuentes de usuario.
2. Baja el tar de Nerd Fonts Symbols (solo los símbolos, no las fuentes completas).
3. Lo descomprime.
4. Borra el `.tar.xz`.
5. Refresca la caché de fuentes (`fc-cache`).
6. Verifica que esté instalada con `fc-list`.

Si el último comando te muestra algo con `Symbols Nerd Font`, quedó bien.

## 7. Tema GTK oscuro: WhiteSur

Uso el tema WhiteSur (una versión de macOS Big Sur para GTK) en modo oscuro.

~~~bash
mkdir -p ~/.themes
cd ~/.themes
git clone https://github.com/vinceliuice/WhiteSur-gtk-theme.git
cd ~/.themes/WhiteSur-gtk-theme
./install.sh -d ~/.themes -l -c Dark
~~~

Los flags son:

- `-d ~/.themes`: instala el tema en tu carpeta de usuario, no en el sistema.
- `-l`: variante "libadwaita".
- `-c Dark`: colores oscuros.

Después, para que las apps GTK lo usen, abrís `nwg-look` (ya lo instalaste) y lo elegís, o tocás el archivo de config de GTK directamente.

## 8. Fuentes: FiraCode Nerd Font

Esta es la que uso en Foot (el terminal) y en Waybar.

~~~bash
mkdir -p ~/.local/share/fonts
cd ~/.local/share/fonts
curl -fLo "FiraCode.tar.xz" https://github.com/ryanoasis/nerd-fonts/releases/latest/download/FiraCode.tar.xz
tar -xf FiraCode.tar.xz
rm FiraCode.tar.xz
fc-cache -fv
~~~

Mismo proceso que la Symbols: bajar, descomprimir, borrar el tar, refrescar caché.

## 9. Iconos: Tela (rojo)

Uso el tema de iconos Tela en variante roja.

~~~bash
cd ~/.local/share/icons
git clone https://github.com/vinceliuice/Tela-icon-theme.git
cd Tela-icon-theme
./install.sh red
~~~

Después lo elegís con `nwg-look` o editando la config de GTK.

## 10. Aplicar todo

Una vez instalado todo, tenés que:

- Elegir el tema GTK WhiteSur y los iconos Tela con `nwg-look`.
- Copiar los dotfiles (siguiente sección).
- Recargar Sway con `swaymsg reload` o cerrar y volver a entrar.

Si Waybar se ve rara o no aparece, revisá que `waybar` esté instalado y que los scripts tengan permiso de ejecución (lo cubro abajo).

---

## Cómo clonar

El repo es `https://github.com/brayanroussel/rousway.git`.

Por HTTPS:

~~~bash
cd ~
git clone https://github.com/brayanroussel/rousway.git ~/rousway-dotfiles
cd ~/rousway-dotfiles
~~~

Si tenés 2FA, cuando git te pida contraseña pegás un Personal Access Token (GitHub → Settings → Developer settings → Tokens (classic), con permiso `repo`).

Por SSH, si vas a estar tocando esto seguido:

~~~bash
ssh-keygen -t ed25519 -C "tu-correo@ejemplo.com"
cat ~/.ssh/id_ed25519.pub
~~~

Pegás la clave en GitHub (Settings → SSH and GPG keys → New SSH key) y clonás:

~~~bash
git clone git@github.com:brayanroussel/rousway.git ~/rousway-dotfiles
cd ~/rousway-dotfiles
~~~

Para chequear:

~~~bash
tree -L 2
~~~

---

## Cómo mover las configs a su lugar después de clonar

Todo a mano. Sin scripts automáticos, para que veas exactamente qué se mueve.

### 0. Backup de lo que tengas ahora

~~~bash
BACKUP="$HOME/dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP"
cp -a ~/.config/fastfetch "$BACKUP/" 2>/dev/null || true
cp -a ~/.config/waybar   "$BACKUP/" 2>/dev/null || true
cp -a ~/.config/sway     "$BACKUP/" 2>/dev/null || true
cp -a ~/.config/foot     "$BACKUP/" 2>/dev/null || true
echo "Backup en: $BACKUP"
~~~

### 1. Copiar las configs

Cada carpeta de `config/` va a `~/.config/` con el mismo nombre.

~~~bash
cd ~/rousway-dotfiles
mkdir -p ~/.config

rm -rf ~/.config/fastfetch ~/.config/waybar ~/.config/sway ~/.config/foot

cp -a config/fastfetch ~/.config/
cp -a config/waybar   ~/.config/
cp -a config/sway     ~/.config/
cp -a config/foot     ~/.config/
~~~

Comprobá:

~~~bash
ls ~/.config/fastfetch ~/.config/waybar ~/.config/sway ~/.config/foot
~~~

### 2. Permisos a los scripts internos

Algunos scripts viven adentro de las configs (por ejemplo `~/.config/sway/scripts/`). Sin permiso de ejecución no corren.

~~~bash
chmod +x ~/.config/sway/scripts/*.sh   2>/dev/null || true
chmod +x ~/.config/sway/scripts/*.fish 2>/dev/null || true
chmod +x ~/.config/waybar/scripts/*.sh 2>/dev/null || true
~~~

### 3. Instalar los scripts globales

Los `rousway-*`. Como los usaba antes, van a `/usr/local/bin`. Si no querés usar `sudo`, van a `~/.local/bin`.

En `/usr/local/bin`:

~~~bash
sudo mkdir -p /usr/local/bin
sudo install -m 755 ~/rousway-dotfiles/scripts/* /usr/local/bin/
~~~

En `~/.local/bin` (acordate de tenerlo en el PATH):

~~~bash
mkdir -p ~/.local/bin
install -m 755 ~/rousway-dotfiles/scripts/* ~/.local/bin/
~~~

Verificá:

~~~bash
ls /usr/local/bin/rousway-*
~~~

### 4. Recargar Sway

~~~bash
swaymsg reload
~~~

O cerrás sesión y volvés a entrar. Si Waybar quedó rara:

~~~bash
pkill waybar
waybar &
~~~

### 5. Comprobaciones

~~~bash
swaymsg -t get_version
pgrep -a waybar
rousway-launcher --help 2>/dev/null || true
~~~

Si un módulo de Waybar no aparece, casi siempre es porque falta el script o una dependencia. Mirá `~/.config/waybar/config` y `~/.config/waybar/scripts/`.

---

## Adaptarlo a otra máquina

**Estos dotfiles no van a funcionar tal cual en otra PC.** Están hechos para mi hardware. Si los copiás a otro lado, probablemente tengas que tocar estas cosas:

**Monitores.** Los nombres de salida cambian de una PC a otra.

~~~bash
swaymsg -t get_outputs
~~~

Editá las líneas `output` en `~/.config/sway/config` y lo que haga falta en `rousway-display` / `rousway-monitor`.

**Teclado.** Layout y repeat rate.

~~~bash
swaymsg -t get_inputs
~~~

Mirá `~/.config/sway/keyboard.conf` y `rousway-keyboard`.

**Waybar.** Si un módulo no aparece, revisá que el script exista, sea ejecutable y que la ruta en `config` sea la correcta.

**Foot.** Fuente, colores, tamaño. Todo en `foot.ini`.

**Audio.** Si tus sinks/sources tienen otro nombre, los atajos y `rousway-audiocontrol` no van a andar tal cual.

~~~bash
wpctl status
~~~

**Wallpapers.** Las rutas están metidas en `rousway-wallpaper`, `rousway-wallpaper-restore`, el `config` de Sway y `restore-wallpaper.sh`. Cambialas por las tuyas.

**Tema e iconos.** `rousway-theme`, la config de Sway y `style.css` de Waybar.

Para ver todo lo que tengas que cambiar de una:

~~~bash
grep -R "/home/brayan" ~/rousway-dotfiles
grep -R "/home/rou"    ~/rousway-dotfiles
grep -R "HDMI\|DP-\|eDP" ~/rousway-dotfiles/config
grep -R "xkb\|repeat"   ~/rousway-dotfiles/config
~~~

Adaptá lo que aparezca a tu usuario, tus monitores y tus dispositivos.

---

## Si querés aportar

No es un proyecto que esté buscando colaboradores ni nada parecido. Si igual te encontrás con algo que se puede mejorar, hacé fork y abrí un PR. Lo voy a mirar cuando pueda.

Teniendo en cuenta que esto es para mi máquina, cualquier cambio que mandes probablemente necesite ajustes de mi lado. Cuanto más genérico y explicado venga, más fácil es que lo tome.

---

## Licencia

MIT. Podés copiar, modificar y redistribuir lo que quieras, sin garantía de ningún tipo.

---

## Créditos

Todo armado por mí (Brayan Roussel), con Sway, Waybar, Foot y Fastfetch de base, más los scripts que fui escribiendo según lo que necesitaba.

Repo: https://github.com/brayanroussel/rousway

---

## Capturas

![Captura 1](screenshots/01-captura.png)
![Captura 2](screenshots/02-captura.png)
![Captura 3](screenshots/03-captura.png)
![Captura 4](screenshots/04-captura.png)
![Captura 5](screenshots/05-captura.png)
![Captura 6](screenshots/06-captura.png)
![Captura 7](screenshots/07-captura.png)
![Captura 8](screenshots/08-captura.png)
![Captura 9](screenshots/09-captura.png)

---

