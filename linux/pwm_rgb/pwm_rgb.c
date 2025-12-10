#include <linux/module.h> // basic kernel module definitions
#include <linux/platform_device.h> // platform driver/device definitions
#include <linux/mod_devicetable.h> // of_device_id, MODULE_DEVICE_TABLE
#include <linux/io.h> // iowrite32/ioread32 functions
#include <linux/mutex.h> // mutex defintions
#include <linux/miscdevice.h> // miscdevice defintions
#include <linux/types.h> // data types like u32, u16, etc.
#include <linux/fs.h> // copy_to_user, etc.
#include <linux/kstrtox.h> // kstrtou8, etc.

/* memory map:
* 0xff200020 : r_duty_cycle
* 0xff200024 : g_duty_cycle
* 0xff200028 : b_duty_cycle
* 0xff20002C : pwm_period
*/

#define R_DUTY_CYCLE_OFFSET 0
#define G_DUTY_CYCLE_OFFSET 4
#define B_DUTY_CYCLE_OFFSET 8
#define PWM_PERIOD_OFFSET 12
#define SPAN 16

/**
* struct pwm_rgb_dev - Private pwm rgb device struct.
* @base_addr: Pointer to the component's base address
* @r_duty_cycle: Address of the r_duty_cycle register
* @g_duty_cycle: Address of the g_duty_cycle register
* @b_duty_cycle: Pointer to the b_duty_cycle register
* @pwm_period: Pointer to the pwm_period register
* @miscdev: miscdevice used to create a character device
* @lock: mutex used to prevent concurrent writes to memory
*
* An pwm_rgb_dev struct gets created for each pwm rgb component.
*/
struct pwm_rgb_dev {
    void __iomem *base_addr;
    void __iomem *r_duty_cycle;
    void __iomem *g_duty_cycle;
    void __iomem *b_duty_cycle;
    void __iomem *pwm_period;
    struct miscdevice miscdev;
    struct mutex lock;
};



/**
* r_duty_cycle_show() - Return the r_duty_cycle value
* to user-space via sysfs.
* @dev: Device structure for the pwm_rgb component. This
* device struct is embedded in the pwm_rgb' device struct.
* @attr: Unused.
* @buf: Buffer that gets returned to user-space.
*
* Return: The number of bytes read.
*/
static ssize_t r_duty_cycle_show(struct device *dev,
    struct device_attribute *attr, char *buf)
{
    u32 r_duty_cycle;
    struct pwm_rgb_dev *priv = dev_get_drvdata(dev);
    r_duty_cycle = ioread32(priv->r_duty_cycle);
    return scnprintf(buf, PAGE_SIZE, "%u\n", r_duty_cycle);
}
/**
* r_duty_cycle_store() - Store the r_duty_cycle value.
* @dev: Device structure for the pwm_rgb component. This
* device struct is embedded in the pwm_rgb
* platform device struct.
* @attr: Unused.
* @buf: Buffer that contains the stop_button value being written.
* @size: The number of bytes being written.
*
* Return: The number of bytes stored.
*/
static ssize_t r_duty_cycle_store(struct device *dev,
struct device_attribute *attr, const char *buf, size_t size)
{
    u32 r_duty_cycle;
    int ret;
    struct pwm_rgb_dev *priv = dev_get_drvdata(dev);
    // Parse the string we received as an unsigned 32-bit int
    // See https://elixir.bootlin.com/linux/latest/source/lib/kstrtox.c#L289
    ret = kstrtouint(buf, 0, &r_duty_cycle);
    if (ret < 0) 
    {
        return ret;
    }
    iowrite32(r_duty_cycle, priv->r_duty_cycle);
    // Write was successful, so we return the number of bytes we wrote.
    return size;
}



/**
* g_duty_cycle_show() - Return the g_duty_cycle value
* to user-space via sysfs.
* @dev: Device structure for the pwm_rgb component. This
* device struct is embedded in the pwm_rgb' device struct.
* @attr: Unused.
* @buf: Buffer that gets returned to user-space.
*
* Return: The number of bytes read.
*/
static ssize_t g_duty_cycle_show(struct device *dev,
    struct device_attribute *attr, char *buf)
{
    u32 g_duty_cycle;
    struct pwm_rgb_dev *priv = dev_get_drvdata(dev);
    g_duty_cycle = ioread32(priv->g_duty_cycle);
    return scnprintf(buf, PAGE_SIZE, "%u\n", g_duty_cycle);
}
/**
* g_duty_cycle_store() - Store the g_duty_cycle value.
* @dev: Device structure for the pwm_rgb component. This
* device struct is embedded in the pwm_rgb
* platform device struct.
* @attr: Unused.
* @buf: Buffer that contains the stop_button value being written.
* @size: The number of bytes being written.
*
* Return: The number of bytes stored.
*/
static ssize_t g_duty_cycle_store(struct device *dev,
struct device_attribute *attr, const char *buf, size_t size)
{
    u32 g_duty_cycle;
    int ret;
    struct pwm_rgb_dev *priv = dev_get_drvdata(dev);
    // Parse the string we received as an unsigned 32-bit int
    // See https://elixir.bootlin.com/linux/latest/source/lib/kstrtox.c#L289
    ret = kstrtouint(buf, 0, &g_duty_cycle);
    if (ret < 0) 
    {
        return ret;
    }
    iowrite32(g_duty_cycle, priv->g_duty_cycle);
    // Write was successful, so we return the number of bytes we wrote.
    return size;
}



/**
* b_duty_cycle_show() - Return the b_duty_cycle value
* to user-space via sysfs.
* @dev: Device structure for the pwm_rgb component. This
* device struct is embedded in the pwm_rgb' device struct.
* @attr: Unused.
* @buf: Buffer that gets returned to user-space.
*
* Return: The number of bytes read.
*/
static ssize_t b_duty_cycle_show(struct device *dev,
    struct device_attribute *attr, char *buf)
{
    u32 b_duty_cycle;
    struct pwm_rgb_dev *priv = dev_get_drvdata(dev);
    b_duty_cycle = ioread32(priv->b_duty_cycle);
    return scnprintf(buf, PAGE_SIZE, "%u\n", b_duty_cycle);
}
/**
* b_duty_cycle_store() - Store the b_duty_cycle value.
* @dev: Device structure for the pwm_rgb component. This
* device struct is embedded in the pwm_rgb
* platform device struct.
* @attr: Unused.
* @buf: Buffer that contains the stop_button value being written.
* @size: The number of bytes being written.
*
* Return: The number of bytes stored.
*/
static ssize_t b_duty_cycle_store(struct device *dev,
struct device_attribute *attr, const char *buf, size_t size)
{
    u32 b_duty_cycle;
    int ret;
    struct pwm_rgb_dev *priv = dev_get_drvdata(dev);
    // Parse the string we received as an unsigned 32-bit int
    // See https://elixir.bootlin.com/linux/latest/source/lib/kstrtox.c#L289
    ret = kstrtouint(buf, 0, &b_duty_cycle);
    if (ret < 0) 
    {
        return ret;
    }
    iowrite32(b_duty_cycle, priv->b_duty_cycle);
    // Write was successful, so we return the number of bytes we wrote.
    return size;
}



/**
* pwm_period_show() - Return the pwm_period value
* to user-space via sysfs.
* @dev: Device structure for the pwm_rgb component. This
* device struct is embedded in the pwm_rgb' device struct.
* @attr: Unused.
* @buf: Buffer that gets returned to user-space.
*
* Return: The number of bytes read.
*/
static ssize_t pwm_period_show(struct device *dev,
    struct device_attribute *attr, char *buf)
{
    u32 pwm_period;
    struct pwm_rgb_dev *priv = dev_get_drvdata(dev);
    pwm_period = ioread32(priv->pwm_period);
    return scnprintf(buf, PAGE_SIZE, "%u\n", pwm_period);
}
/**
* pwm_period_store() - Store the pwm_period value.
* @dev: Device structure for the pwm_rgb component. This
* device struct is embedded in the pwm_rgb
* platform device struct.
* @attr: Unused.
* @buf: Buffer that contains the stop_button value being written.
* @size: The number of bytes being written.
*
* Return: The number of bytes stored.
*/
static ssize_t pwm_period_store(struct device *dev,
struct device_attribute *attr, const char *buf, size_t size)
{
    u32 pwm_period;
    int ret;
    struct pwm_rgb_dev *priv = dev_get_drvdata(dev);
    // Parse the string we received as an unsigned 32-bit int
    // See https://elixir.bootlin.com/linux/latest/source/lib/kstrtox.c#L289
    ret = kstrtouint(buf, 0, &pwm_period);
    if (ret < 0) 
    {
        return ret;
    }
    iowrite32(pwm_period, priv->pwm_period);
    // Write was successful, so we return the number of bytes we wrote.
    return size;
}



// Define sysfs attributes
static DEVICE_ATTR_RW(r_duty_cycle);
static DEVICE_ATTR_RW(g_duty_cycle);
static DEVICE_ATTR_RW(b_duty_cycle);
static DEVICE_ATTR_RW(pwm_period);

// Create an attribute group so the device core can
// export the attributes for us.
static struct attribute *pwm_rgb_attrs[] = {
    &dev_attr_r_duty_cycle.attr,
    &dev_attr_g_duty_cycle.attr,
    &dev_attr_b_duty_cycle.attr,
    &dev_attr_pwm_period.attr,
    NULL,
};
ATTRIBUTE_GROUPS(pwm_rgb);




/**
* pwm_rgb_read() - Read method for the pwm_rgb char device
* @file: Pointer to the char device file struct.
* @buf: User-space buffer to read the value into.
* @count: The number of bytes being requested.
* @offset: The byte offset in the file being read from.
*
* Return: On success, the number of bytes written is returned and the
* offset @offset is advanced by this number. On error, a negative error
* value is returned.
*/
static ssize_t pwm_rgb_read(struct file *file, char __user *buf,
    size_t count, loff_t *offset)
{
    size_t ret;
    u32 val;
    /*
    * Get the device's private data from the file struct's private_data
    * field. The private_data field is equal to the miscdev field in the
    * pwm_rgb_dev struct. container_of returns the
    * pwm_rgb_dev struct that contains the miscdev in private_data.
    */
    struct pwm_rgb_dev *priv = container_of(file->private_data,
    struct pwm_rgb_dev, miscdev);
    // Check file offset to make sure we are reading from a valid location.
    if (*offset < 0) 
    {
        // We can't read from a negative file position.
        return -EINVAL;
    }
    if (*offset >= SPAN) {
        // We can't read from a position past the end of our device.
        return 0;
    }
    if ((*offset % 0x4) != 0) 
    {
        // Prevent unaligned access.
        pr_warn("pwm_rgb_read: unaligned access\n");
        return -EFAULT;
    }
    val = ioread32(priv->base_addr + *offset);
    // Copy the value to userspace.
    ret = copy_to_user(buf, &val, sizeof(val));
    if (ret == sizeof(val)) {
        pr_warn("pwm_rgb_read: nothing copied\n");
        return -EFAULT;
    }
    // Increment the file offset by the number of bytes we read.
    *offset = *offset + sizeof(val);
    return sizeof(val);
}

/**
* pwm_rgb_write() - Write method for the pwm_rgb char device
* @file: Pointer to the char device file struct.
* @buf: User-space buffer to read the value from.
* @count: The number of bytes being written.
* @offset: The byte offset in the file being written to.
*
* Return: On success, the number of bytes written is returned and the
* offset @offset is advanced by this number. On error, a negative error
* value is returned.
*/
static ssize_t pwm_rgb_write(struct file *file, const char __user *buf,
    size_t count, loff_t *offset)
{
    size_t ret;
    u32 val;
    struct pwm_rgb_dev *priv = container_of(file->private_data,
    struct pwm_rgb_dev, miscdev);
    if (*offset < 0) 
    {
        return -EINVAL;
    }
    if (*offset >= SPAN) 
    {
        return 0;
    }
    if ((*offset % 0x4) != 0) 
    {
        pr_warn("pwm_rgb_write: unaligned access\n");
        return -EFAULT;
    }
    mutex_lock(&priv->lock);
    // Get the value from userspace.
    ret = copy_from_user(&val, buf, sizeof(val));
    if (ret != sizeof(val)) 
    {
        iowrite32(val, priv->base_addr + *offset);
        // Increment the file offset by the number of bytes we wrote.
        *offset = *offset + sizeof(val);
        // Return the number of bytes we wrote.
        ret = sizeof(val);
    }
    else 
    {
        pr_warn("pwm_rgb_write: nothing copied from user space\n");
        ret = -EFAULT;
    }
    mutex_unlock(&priv->lock);
    return ret;
}



/**
* pwm_rgb_fops - File operations supported by the
* pwm_rgb driver
* @owner: The pwm_rgb driver owns the file operations; this
* ensures that the driver can't be removed while the
* character device is still in use.
* @read: The read function.
* @write: The write function.
* @llseek: We use the kernel's default_llseek() function; this allows
* users to change what position they are writing/reading to/from.
*/
static const struct file_operations pwm_rgb_fops = {
    .owner = THIS_MODULE,
    .read = pwm_rgb_read,
    .write = pwm_rgb_write,
    .llseek = default_llseek,
};




static int pwm_rgb_probe(struct platform_device *pdev)
{
    size_t ret;
    struct pwm_rgb_dev *priv;
    /*
    * Allocate kernel memory for the pwm_rgb device and set it to 0.
    * GFP_KERNEL specifies that we are allocating normal kernel RAM;
    * see the kmalloc documentation for more info. The allocated memory
    * is automatically freed when the device is removed.
    */
    priv = devm_kzalloc(&pdev->dev, sizeof(struct pwm_rgb_dev),
    GFP_KERNEL);
    if (!priv) 
    {
        pr_err("Failed to allocate memory\n");
        return -ENOMEM;
    }
    /*
    * Request and remap the device's memory region. Requesting the region
    * make sure nobody else can use that memory. The memory is remapped
    * into the kernel's virtual address space because we don't have access
    * to physical memory locations.
    */
    priv->base_addr = devm_platform_ioremap_resource(pdev, 0);
    if (IS_ERR(priv->base_addr)) 
    {
        pr_err("Failed to request/remap platform device resource\n");
        return PTR_ERR(priv->base_addr);
    }
    // Set the memory addresses for each register.
    priv->r_duty_cycle = priv->base_addr + R_DUTY_CYCLE_OFFSET;
    priv->g_duty_cycle = priv->base_addr + G_DUTY_CYCLE_OFFSET;
    priv->b_duty_cycle = priv->base_addr + B_DUTY_CYCLE_OFFSET;
    priv->pwm_period = priv->base_addr + PWM_PERIOD_OFFSET;

    // Do any initializations when module is loaded
    // iowrite32(<value>, priv-><reg_name>);

    // Initialize the misc device parameters
    priv->miscdev.minor = MISC_DYNAMIC_MINOR;
    priv->miscdev.name = "pwm_rgb";
    priv->miscdev.fops = &pwm_rgb_fops;
    priv->miscdev.parent = &pdev->dev;

    // Register the misc device; this creates a char dev at /dev/pwm_rgb
    ret = misc_register(&priv->miscdev);
    if (ret) 
    {
        pr_err("Failed to register misc device");
        return ret;
    }
    /* Attach the pwm_rgb's private data to the platform device's struct.
    * This is so we can access our state container in the other functions.
    */
    platform_set_drvdata(pdev, priv);
    pr_info("pwm_rgb_probe successful\n");
    return 0;
}
/**
* pwm_rgb_remove() - Remove an pwm_rgb device.
* @pdev: Platform device structure associated with our pwm_rgb device.
*
* This function is called when an pwm_rgb devicee is removed or
* the driver is removed.
*/
static void pwm_rgb_remove(struct platform_device *pdev)
{
    // Get the pwm_rgb's private data from the platform device.
    struct pwm_rgb_dev *priv = platform_get_drvdata(pdev);

    // Any writes to do when the module is removed
    // iowrite32(0x0, priv-><reg_name>);

    // Deregister the misc device and remove the /dev/pwm_rgb file.
    misc_deregister(&priv->miscdev);
    pr_info("pwm_rgb_remove successful\n");
    return;
}

/*
* Define the compatible property used for matching devices to this driver,
* then add our device id structure to the kernel's device table. For a device
* to be matched with this driver, its device tree node must use the same
* compatible string as defined here.
*/
static const struct of_device_id pwm_rgb_of_match[] = {
    { .compatible = "mcabee,pwm_rgb", },
    { }
};
MODULE_DEVICE_TABLE(of, pwm_rgb_of_match);
/**
* struct pwm_rgb_driver - Platform driver struct for the pwm_rgb driver
* @probe: Function that's called when a device is found
* @remove: Function that's called when a device is removed
* @driver.owner: Which module owns this driver
* @driver.name: Name of the pwm_rgb driver
* @driver.of_match_table: Device tree match table
*/
static struct platform_driver pwm_rgb_driver = {
    .probe = pwm_rgb_probe,
    .remove = pwm_rgb_remove,
    .driver = {
        .owner = THIS_MODULE,
        .name = "pwm_rgb",
        .of_match_table = pwm_rgb_of_match,
        .dev_groups = pwm_rgb_groups,
    },
};
/*
* We don't need to do anything special in module init/exit.
* This macro automatically handles module init/exit.
*/
module_platform_driver(pwm_rgb_driver);

MODULE_LICENSE("Dual MIT/GPL");
MODULE_AUTHOR("Robert McAbee");
MODULE_DESCRIPTION("pwm_rgb driver");
MODULE_VERSION("1.0");