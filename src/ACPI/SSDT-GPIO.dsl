/*
 * Enables GPIO device and pinning for Trackpad and Primary/Secondary displays.
 * @see https://github.com/VoodooI2C/VoodooI2C/blob/master/Documentation/GPIO%20Pinning.md
 *
 * Refer to the below issue comment for GPIO pin calculations:
 * https://github.com/Qonfused/ASUS-ZenBook-Duo-14-UX481-Hackintosh/issues/24#issuecomment-1399232818
 */
DefinitionBlock ("", "SSDT", 2, "UX481", "GPI0", 0x00000000)
{
    External (_SB_.PCI0.I2C0.TPL1, DeviceObj)
    External (_SB_.PCI0.I2C1.ETPD, DeviceObj)
    External (_SB_.PCI0.I2C3.TPL0, DeviceObj)
    External (GPHD, IntObj)
    External (USTP, IntObj)
    // config.plist ACPI > Patch renames
    External (_SB_.PCI0.I2C1.ETPD.XCRS, MethodObj)
    External (_SB_.PCI0.I2C0.TPL1.XCRS, MethodObj)
    External (_SB_.PCI0.I2C3.TPL0.XCRS, MethodObj)

    If (_OSI ("Darwin"))
    {
        // Enables _STA method in GPIO device
        GPHD = Zero
        // Enables correct SSCN and FMCN bus timings for each I2C controller.
        USTP = One
    }

    // GPIO - Trackpad
    Scope (_SB.PCI0.I2C1.ETPD)
    {
        Name (SBFG, ResourceTemplate ()
        {
            GpioInt (Level, ActiveLow, ExclusiveAndWake, PullDefault, 0x0000,
                "\\_SB.PCI0.GPI0", 0x00, ResourceConsumer, ,
                )
                {   // Pin list
                    0x006D  // TOUCHPAD_INTR# is GPP_D13 (GPIO base 0x60 + 13).
                }
        })
        
        Method (_CRS, 0, Serialized)
        {
            Name (SBFB, ResourceTemplate ()
            {
                I2cSerialBusV2 (0x0015, ControllerInitiated, 0x00061A80,
                    AddressingMode7Bit, "\\_SB.PCI0.I2C1",
                    0x00, ResourceConsumer, , Exclusive,
                    )
            })
            If (_OSI ("Darwin"))
            {
                Return (ConcatenateResTemplate (SBFB, SBFG))
            }
            Else { Return (XCRS ()) }
        }
    }

    // GPIO - Primary Display Touchscreen
    // The UX481FA DSDT has no TPL1. Only override the method OpenCore renamed.
    If (CondRefOf (\_SB.PCI0.I2C0.TPL1.XCRS))
    {
        Scope (_SB.PCI0.I2C0.TPL1)
        {
            Name (SBFG, ResourceTemplate ()
            {
                GpioInt (Level, ActiveLow, ExclusiveAndWake, PullDefault, 0x0000,
                    "\\_SB.PCI0.GPI0", 0x00, ResourceConsumer, ,
                    )
                    {   // Pin list
                        0x0072
                    }
            })

            Method (_CRS, 0, Serialized)
            {
                Name (SBFB, ResourceTemplate ()
                {
                    I2cSerialBusV2 (0x0010, ControllerInitiated, 0x00061A80,
                        AddressingMode7Bit, "\\_SB.PCI0.I2C0",
                        0x00, ResourceConsumer, _Y00, Exclusive,
                        )
                })
                CreateWordField(SBFB, \_SB.PCI0.I2C0.TPL1._CRS._Y00._ADR, ADR0)
                ADR0 = 0x10 // DerefOf (SADR [MTLI])

                If (_OSI ("Darwin"))
                {
                    Return (ConcatenateResTemplate (SBFB, SBFG))
                }
                Else { Return (XCRS ()) }
            }
        }
    }

    // GPIO - Secondary Display Touchscreen
    Scope (_SB.PCI0.I2C3.TPL0)
    {
        Name (SBFG, ResourceTemplate ()
        {
            GpioInt (Level, ActiveLow, ExclusiveAndWake, PullDefault, 0x0000,
                "\\_SB.PCI0.GPI0", 0x00, ResourceConsumer, ,
                )
                {   // Pin list
                    0x0032
                }
        })

        Method (_CRS, 0, Serialized)
        {
            Name (SBFB, ResourceTemplate ()
            {
                I2cSerialBusV2 (0x0010, ControllerInitiated, 0x00061A80,
                    AddressingMode7Bit, "\\_SB.PCI0.I2C3",
                    0x00, ResourceConsumer, _Y01, Exclusive,
                    )
            })
            CreateWordField(SBFB, \_SB.PCI0.I2C3.TPL0._CRS._Y01._ADR, ADR0)
            ADR0 = 0x10 // DerefOf (SADR [TPLI])

            If (_OSI ("Darwin"))
            {
                Return (ConcatenateResTemplate (SBFB, SBFG))
            }
            Else { Return (XCRS ()) }
        }
    }
}