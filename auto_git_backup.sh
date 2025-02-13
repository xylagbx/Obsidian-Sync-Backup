# /usr/bin/rsync -a --delete --exclude={'.obsidian','.git','deletedFiles.txt','auto_git_backup.sh','.gitignore'} '/Users/username/Library/Mobile Documents/iCloud~md~obsidian/Documents/ObsidianVaultName' /Users/username

basepath=$(cd `dirname $0`; pwd)
cd  $basepath

ctime=$(date +"%Y-%m-%d %H:%M:%S")
git_status=$(git status --porcelain)
deleted=$(echo "${git_status}" | grep -E 'D ')

if [ ${#deleted} != 0 ]
then
	echo ${ctime} >> deletedFiles.txt
	echo "${deleted}" >> deletedFiles.txt
	echo "" >> deletedFiles.txt

	echo -e "****************************" "\n" ${ctime} "\n" "${deleted}" "\n" "***************************" | mail -s "Recently deleted Obsidian files" username
fi

commit_message="Auto backup: ${ctime}"
commit_message+=$'\n'${git_status}

git add .
git commit -m "${commit_message}"
