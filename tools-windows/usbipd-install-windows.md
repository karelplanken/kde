<a href="../README.md">Back to README</a>

# USB Devices in WSL with usbipd-win

WSL 2 has no direct access to USB devices. [usbipd-win](https://github.com/dorssel/usbipd-win) shares a device that is plugged into Windows with WSL. I use it to flash and debug microcontrollers such as the Raspberry Pi Pico and Arduino boards from Ubuntu. See also Microsoft's guide on [connecting USB devices to WSL](https://learn.microsoft.com/en-us/windows/wsl/connect-usb).

## Install usbipd-win

In PowerShell run:

```powershell
winget install -e --id dorssel.usbipd-win
```

Restart the terminal and check the version:

```powershell
usbipd --version
```

## Attach a Device to WSL

1. Plug in the device and look up its bus ID, e.g. `4-2`:

    ```powershell
    usbipd list
    ```

2. Share the device. This requires an elevated terminal, but only once per device since the setting persists:

    ```powershell
    usbipd bind --busid <busid>
    ```

3. Open an Ubuntu terminal to make sure WSL is running, then attach the device from a normal PowerShell terminal:

    ```powershell
    usbipd attach --wsl --busid <busid>
    ```

    While attached to WSL, the device is not available in Windows.

4. Verify in Ubuntu that the device is visible:

    ```bash
    lsusb
    ```

    If `lsusb` is not found, install it with `sudo apt install usbutils`. Boards with a USB serial port usually show up as `/dev/ttyACM0` or `/dev/ttyUSB0`.

## Serial Port Permissions

If opening the serial port fails with `Permission denied`, add yourself to the `dialout` group:

```bash
sudo usermod -aG dialout "$USER"
```

Run `wsl --shutdown` in PowerShell and reopen Ubuntu for this to take effect. Note that this stops all running WSL distributions.

## Boards That Reset

A device has to be attached again after it is unplugged or resets, which microcontrollers do when flashed. Let usbipd re-attach it automatically:

```powershell
usbipd attach --wsl --busid <busid> --auto-attach
```

Keep this terminal open: the command runs until you stop it with <kbd>Ctrl</kbd>+<kbd>C</kbd>. A board that enters a bootloader may identify as a different USB device, in which case that device needs its own `usbipd bind`.

## Return the Device to Windows

```powershell
usbipd detach --busid <busid>
```

To stop sharing it altogether, run in an elevated terminal:

```powershell
usbipd unbind --busid <busid>
```

<a href="../README.md">Back to README</a>
