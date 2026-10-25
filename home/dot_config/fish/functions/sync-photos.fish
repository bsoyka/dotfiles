function sync-photos
    set local_dir "/Volumes/Baymax/Photography Archives"
    set remote_dir ":s3,provider=AWS,env_auth=true,region=us-east-2:soyka-photo-archives"

    # Make sure the local directory exists (currently attached)
    if test -d $local_dir
        echo "Found local directory $local_dir. Starting sync..."
    else
        echo "Local directory $local_dir not found. Is Baymax plugged in?"
        return 1
    end

    echo "Cleaning ._ files..."
    dot_clean $local_dir

    echo "Cleaning .DS_Store files..."
    find $local_dir -name ".DS_Store" -delete

    # copy (not sync) so files removed locally are never deleted from the archive
    echo "Backing up to AWS S3..."
    rclone copy $local_dir $remote_dir \
        --checksum --fast-list --progress \
        --exclude "._*" --exclude ".DS_Store" \
        $argv

    echo "Sync complete!"
end
